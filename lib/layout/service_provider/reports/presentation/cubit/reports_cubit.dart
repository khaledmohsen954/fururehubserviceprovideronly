import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:futurehube/core/network/status_state.dart';

import '../../data/model/report_model.dart';
import '../../data/repo/reports_repo.dart';

part 'reports_state.dart';

class ReportsCubit extends Cubit<ReportsState> {
  ReportsCubit(this.repo)
    : super(ReportsState(from: DateTime.now(), to: DateTime.now()));
  final ReportsRepo repo;
  int _request = 0;
  Future<void> load({
    ReportKind? kind,
    Period? period,
    DateTime? from,
    DateTime? to,
    String? employeeId,
  }) async {
    if (isClosed) return;
    final ticket = ++_request;
    emit(
      state.copyWith(
        kind: kind,
        period: period,
        from: from,
        to: to,
        employeeId: employeeId,
        data: const StatusState.loading(),
        more: const StatusState.initial(),
      ),
    );
    final r = await repo.get(
      state.kind,
      state.from,
      state.to,
      employeeId: state.employeeId,
    );
    if (isClosed || ticket != _request) return;
    r.fold(
      (f) => emit(state.copyWith(data: StatusState.failure(f))),
      (p) => emit(state.copyWith(data: StatusState.success(p))),
    );
  }

  Future<void> next() async {
    final old = state.data.data;
    if (isClosed || old == null || !old.hasMore || state.more.isLoading) return;
    final ticket = _request;
    emit(state.copyWith(more: const StatusState.loading()));
    final r = await repo.get(
      state.kind,
      state.from,
      state.to,
      employeeId: state.employeeId,
      page: old.page + 1,
    );
    if (isClosed || ticket != _request) return;
    r.fold(
      (f) => emit(state.copyWith(more: StatusState.failure(f))),
      (p) => emit(
        state.copyWith(
          more: const StatusState.success(true),
          data: StatusState.success(
            ReportPage(
              [...old.rows, ...p.rows],
              p.page,
              p.hasMore && p.page > old.page,
            ),
          ),
        ),
      ),
    );
  }
}
