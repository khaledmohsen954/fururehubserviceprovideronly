part of 'order_details_cubit.dart';

class OrderDetailsState extends Equatable {
  const OrderDetailsState({this.order = const StatusState.initial()});
  final StatusState<OrderModel> order;
  OrderDetailsState copyWith({StatusState<OrderModel>? order}) =>
      OrderDetailsState(order: order ?? this.order);
  @override
  List<Object?> get props => [order];
}
