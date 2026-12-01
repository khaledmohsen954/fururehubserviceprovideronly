import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:futurehube/core/network/status_state.dart';

import '../../data/model/order_model.dart';
import '../../data/repo/orders_repo.dart';
part 'order_details_state.dart';

class OrderDetailsCubit extends Cubit<OrderDetailsState> {
  OrderDetailsCubit(this.repo) : super(const OrderDetailsState());
  final OrdersRepo repo;
  Future<void> load(OrderModel summary) async {
    if (isClosed || state.order.isLoading) return;
    emit(state.copyWith(order: const StatusState.loading()));
    final r = await repo.detail(summary);
    if (isClosed) return;
    r.fold(
      (f) => emit(state.copyWith(order: StatusState.failure(f))),
      (o) => emit(state.copyWith(order: StatusState.success(o))),
    );
  }
}
