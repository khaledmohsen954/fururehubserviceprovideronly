part of 'orders_cubit.dart';

class OrdersState extends Equatable {
  const OrdersState({
    this.group = OrderGroup.fuel,
    this.pending = false,
    this.rows = const StatusState.initial(),
    this.more = const StatusState.initial(),
  });
  final OrderGroup group;
  final bool pending;
  final StatusState<OrderPage> rows;
  final StatusState<bool> more;
  OrdersState copyWith({
    OrderGroup? group,
    bool? pending,
    StatusState<OrderPage>? rows,
    StatusState<bool>? more,
  }) => OrdersState(
    group: group ?? this.group,
    pending: pending ?? this.pending,
    rows: rows ?? this.rows,
    more: more ?? this.more,
  );
  @override
  List<Object?> get props => [group, pending, rows, more];
}
