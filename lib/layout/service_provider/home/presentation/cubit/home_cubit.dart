import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:futurehube/core/network/status_state.dart';

import '../../../orders/data/model/order_model.dart';
import '../../../orders/data/repo/orders_repo.dart';
import '../../data/model/branch_model.dart';
import '../../data/repo/branches_repo.dart';

part 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this.branches, this.orders) : super(const HomeState());
  final BranchesRepo branches;
  final OrdersRepo orders;
  void select(BranchModel? branch) =>
      emit(state.copyWith(branch: branch, clearBranch: branch == null));
  Future<void> refresh() => Future.wait([refreshBranches(), refreshOrders()]);
  Future<void> refreshBranches() async {
    if (isClosed || state.branches.isLoading) return;
    emit(state.copyWith(branches: const StatusState.loading()));
    final r = await branches.assigned();
    if (isClosed) return;
    r.fold(
      (f) => emit(state.copyWith(branches: StatusState.failure(f))),
      (b) => emit(
        state.copyWith(
          branches: StatusState.success(b),
          clearBranch: !b.any((v) => v.id == state.branch?.id),
        ),
      ),
    );
  }

  Future<void> refreshOrders() async {
    if (isClosed || state.orders.isLoading) return;
    emit(state.copyWith(orders: const StatusState.loading()));
    final r = await orders.list(OrderGroup.fuel);
    if (isClosed) return;
    r.fold(
      (f) => emit(state.copyWith(orders: StatusState.failure(f))),
      (p) => emit(state.copyWith(orders: StatusState.success(p))),
    );
  }
}
