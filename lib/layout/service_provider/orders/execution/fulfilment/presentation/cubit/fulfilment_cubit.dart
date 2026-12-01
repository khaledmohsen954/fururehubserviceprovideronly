import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:futurehube/core/error/failure.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:futurehube/core/network/status_state.dart';
import 'package:futurehube/core/services/photo_evidence.dart';
import 'package:futurehube/core/utils/validators.dart';

import '../../../../data/model/order_model.dart';
import '../../data/repo/execution_repo.dart';
import '../../data/repo/pump_journal.dart';

enum FulfilStep {
  checking,
  pending,
  plate,
  code,
  pump,
  completed,
  cancelled,
  readOnly,
  shortOrder,
  review,
}

enum FulfilTask { receive, cancel, plate, sendCode, complete, pump }

class FulfilmentState extends Equatable {
  const FulfilmentState(
    this.step, {
    this.tasks = const {},
    this.resendAt,
    this.last,
  });
  final FulfilStep step;
  final Map<FulfilTask, StatusState<bool>> tasks;
  final FulfilTask? last;
  final DateTime? resendAt;
  bool get busy => tasks.values.any((s) => s.isLoading);
  StatusState<bool> get feedback => tasks[last] ?? const StatusState.initial();
  @override
  List<Object?> get props => [step, tasks, resendAt, last];
}

class FulfilmentCubit extends Cubit<FulfilmentState> {
  FulfilmentCubit(
    this.repo,
    this.journal,
    this.order, {
    DateTime Function()? clock,
  }) : clock = clock ?? DateTime.now,
       super(const FulfilmentState(FulfilStep.checking));
  final ExecutionRepo repo;
  final PumpJournal journal;
  final OrderModel order;
  final DateTime Function() clock;
  FulfilStep get _afterReceipt => order.shortOrder
      ? FulfilStep.shortOrder
      : order.group == OrderGroup.fuel
      ? FulfilStep.plate
      : FulfilStep.code;
  Future<void> initialize() async {
    if (isClosed || state.step != FulfilStep.checking) return;
    var needsPump = false;
    if (order.group == OrderGroup.fuel && order.id != null) {
      try {
        needsPump = await journal.pending(order.id!);
      } on PlatformException {
        /* The latest server response remains available. */
      }
    }
    if (isClosed) return;
    final step = order.isCancelled
        ? FulfilStep.readOnly
        : (needsPump && !order.hasPumpProof) || order.pumpOutstanding
        ? FulfilStep.pump
        : order.reference == null
        ? FulfilStep.readOnly
        : order.isPending
        ? FulfilStep.pending
        : order.isReceived
        ? _afterReceipt
        : FulfilStep.readOnly;
    emit(FulfilmentState(step));
  }

  void _record(
    FulfilTask task,
    StatusState<bool> status, {
    FulfilStep? step,
    DateTime? resendAt,
  }) {
    if (!isClosed) {
      emit(
        FulfilmentState(
          step ?? state.step,
          tasks: {...state.tasks, task: status},
          last: task,
          resendAt: resendAt ?? state.resendAt,
        ),
      );
    }
  }

  Future<bool> _run(
    FulfilTask task,
    Future<Either<Failure, bool>> Function() request,
    FulfilStep target, {
    bool reviewOnUncertain = false,
    DateTime? resendAt,
  }) async {
    if (isClosed || state.busy) return false;
    _record(task, const StatusState.loading());
    final response = await request();
    if (isClosed) return false;
    return response.fold(
      (f) {
        final unknown =
            reviewOnUncertain && (f.statusCode == null || f.statusCode! >= 500);
        _record(
          task,
          StatusState.failure(f),
          step: unknown ? FulfilStep.review : null,
        );
        return false;
      },
      (ok) {
        _record(
          task,
          StatusState.success(ok),
          step: target,
          resendAt: resendAt,
        );
        return true;
      },
    );
  }

  Future<void> receive() async {
    if (state.step != FulfilStep.pending) return;
    await _run(
      FulfilTask.receive,
      () => repo.act(order, OrderAction.receive),
      _afterReceipt,
      reviewOnUncertain: true,
    );
  }

  Future<void> cancel() async {
    if (![
      FulfilStep.pending,
      FulfilStep.plate,
      FulfilStep.code,
      FulfilStep.shortOrder,
    ].contains(state.step)) {
      return;
    }
    await _run(
      FulfilTask.cancel,
      () => repo.act(order, OrderAction.cancel),
      FulfilStep.cancelled,
      reviewOnUncertain: true,
    );
  }

  Future<void> verifyPlate(CapturedPhoto photo) async {
    if (state.step != FulfilStep.plate) return;
    await _run(
      FulfilTask.plate,
      () => repo.plate(order, photo),
      FulfilStep.code,
    );
  }

  Future<void> sendCode() async {
    if (state.step != FulfilStep.code ||
        state.resendAt?.isAfter(clock()) == true) {
      return;
    }
    await _run(
      FulfilTask.sendCode,
      () => repo.act(order, OrderAction.sendCode),
      FulfilStep.code,
      resendAt: clock().add(const Duration(minutes: 2)),
    );
  }

  Future<void> complete(String code) async {
    if (state.step != FulfilStep.code ||
        state.resendAt == null ||
        !Validators.otp(code) ||
        state.busy) {
      return;
    }
    final fuel = order.group == OrderGroup.fuel;
    if (fuel && order.id == null) {
      _record(
        FulfilTask.complete,
        const StatusState.failure(Failure(AppLocaleKey.invalidOrder)),
      );
      return;
    }
    await _run(
      FulfilTask.complete,
      () async {
        final result = await repo.act(
          order,
          OrderAction.complete,
          otp: Validators.digits(code),
        );
        if (result.isRight() && fuel) {
          try {
            await journal.remember(order.id!);
          } on PlatformException {
            /* Keep the acknowledged completion in this screen. */
          }
        }
        return result;
      },
      fuel ? FulfilStep.pump : FulfilStep.completed,
      reviewOnUncertain: true,
    );
  }

  Future<void> upload(CapturedPhoto photo) async {
    final id = order.id;
    if (state.step != FulfilStep.pump || id == null) return;
    await _run(FulfilTask.pump, () async {
      final result = await repo.pump(id, photo);
      if (result.isRight()) {
        try {
          await journal.clear(id);
        } on PlatformException {
          /* Server proof overrides a stale local receipt. */
        }
      }
      return result;
    }, FulfilStep.completed);
  }
}
