import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:futurehube/core/network/status_state.dart';

import '../../data/model/scan_result.dart';
import '../../data/repo/scan_repo.dart';
part 'scan_state.dart';

class ScanCubit extends Cubit<ScanState> {
  ScanCubit(this.repo) : super(const ScanState());
  final ScanRepo repo;
  Future<void> lookup(
    String code, {
    bool vehicleOnly = false,
    required void Function(ScanResult) onResolved,
  }) async {
    if (isClosed || state.result.isLoading || code.trim().isEmpty) return;
    emit(state.copyWith(result: const StatusState.loading()));
    final r = await repo.resolve(code, vehicleOnly: vehicleOnly);
    if (isClosed) return;
    r.fold((f) => emit(state.copyWith(result: StatusState.failure(f))), (v) {
      emit(state.copyWith(result: StatusState.success(v)));
      onResolved(v);
    });
  }
}
