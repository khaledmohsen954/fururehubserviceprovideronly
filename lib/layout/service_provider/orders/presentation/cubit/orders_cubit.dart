import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:futurehube/core/network/status_state.dart';

import '../../data/model/order_model.dart';
import '../../data/repo/orders_repo.dart';
part 'orders_state.dart';

class OrdersCubit extends Cubit<OrdersState> {
  OrdersCubit(this.repo) : super(const OrdersState());
  final OrdersRepo repo;
  int _version = 0;
  Future<void> refresh({OrderGroup? group, bool? pending}) async {
    if (isClosed) return;
    final version = ++_version;
    emit(
      state.copyWith(
        group: group,
        pending: pending,
        rows: const StatusState.loading(),
        more: const StatusState.initial(),
      ),
    );
    final result = await repo.list(state.group, pending: state.pending);
    if (isClosed || version != _version) return;
    result.fold(
      (f) => emit(state.copyWith(rows: StatusState.failure(f))),
      (p) => emit(state.copyWith(rows: StatusState.success(p))),
    );
  }

  Future<void> nextPage() async {
    final old = state.rows.data;
    if (isClosed || old == null || !old.hasMore || state.more.isLoading) return;
    final version = _version;
    emit(state.copyWith(more: const StatusState.loading()));
    final result = await repo.list(
      state.group,
      page: old.page + 1,
      pending: state.pending,
    );
    if (isClosed || version != _version) return;
    result.fold((f) => emit(state.copyWith(more: StatusState.failure(f))), (
      next,
    ) {
      // Servers using offset pagination may repeat a row when a new order arrives.
      final keyed = {
        for (final o in [...old.orders, ...next.orders])
          o.id ?? o.reference!: o,
      };
      emit(
        state.copyWith(
          rows: StatusState.success(
            OrderPage(
              keyed.values.toList(),
              next.page,
              next.hasMore &&
                  next.page > old.page &&
                  keyed.length > old.orders.length,
            ),
          ),
          more: const StatusState.success(true),
        ),
      );
    });
  }
}
