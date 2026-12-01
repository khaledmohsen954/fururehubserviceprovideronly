import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:futurehube/core/network/status_state.dart';
import 'package:futurehube/core/services/photo_evidence.dart';

import '../../../../data/model/order_model.dart';
import '../../data/model/fuel_draft.dart';
import '../../data/repo/execution_repo.dart';

class CreateFuelState extends Equatable {
  const CreateFuelState({
    this.meter = const StatusState.initial(),
    this.create = const StatusState.initial(),
    this.review = false,
  });
  final StatusState<String> meter;
  final StatusState<OrderModel> create;
  final bool review;
  bool get busy => meter.isLoading || create.isLoading;
  @override
  List<Object?> get props => [meter, create, review];
}

class CreateFuelCubit extends Cubit<CreateFuelState> {
  CreateFuelCubit(this.repo) : super(const CreateFuelState());
  final ExecutionRepo repo;
  Future<void> verifyMeter(CapturedPhoto photo) async {
    if (isClosed || state.busy || state.review) return;
    emit(const CreateFuelState(meter: StatusState.loading()));
    final r = await repo.meter(photo);
    if (isClosed) return;
    emit(
      CreateFuelState(meter: r.fold(StatusState.failure, StatusState.success)),
    );
  }

  Future<void> submit(FuelDraft draft) async {
    if (isClosed || state.busy || state.review || state.create.data != null) {
      return;
    }
    emit(
      CreateFuelState(meter: state.meter, create: const StatusState.loading()),
    );
    final r = await repo.create(draft);
    if (isClosed) return;
    // A transport interruption or unrecognizable success response can follow a committed order.
    r.fold(
      (f) => emit(
        CreateFuelState(
          meter: state.meter,
          create: StatusState.failure(f),
          review: f.statusCode == null || f.statusCode! >= 500,
        ),
      ),
      (o) => emit(
        CreateFuelState(meter: state.meter, create: StatusState.success(o)),
      ),
    );
  }
}
