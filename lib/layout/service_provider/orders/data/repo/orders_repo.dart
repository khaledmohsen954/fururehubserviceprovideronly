import 'package:dartz/dartz.dart';
import 'package:futurehube/core/error/failure.dart';
import 'package:futurehube/core/network/api_consumer.dart';
import 'package:futurehube/core/network/handle_dio_request.dart';
import 'package:futurehube/core/network/json_values.dart';

import '../model/order_model.dart';

abstract interface class OrdersRepo {
  Future<Either<Failure, OrderPage>> list(
    OrderGroup group, {
    int page = 1,
    bool pending = false,
  });
  Future<Either<Failure, OrderModel>> detail(OrderModel summary);
}

class OrdersRepoImpl implements OrdersRepo {
  OrdersRepoImpl(this.api, this.language);
  final ApiConsumer api;
  final String Function() language;
  @override
  Future<Either<Failure, OrderPage>> list(
    OrderGroup group, {
    int page = 1,
    bool pending = false,
  }) => handleDioRequest(() async {
    const limit = 20;
    final value = await api.get(
      group.endpoint,
      query: {
        'per_page': limit,
        'page': page,
        if (pending && group == OrderGroup.fuel) 'status': 0,
      },
    );
    return OrderPage.fromJson(value, group, language(), page, limit);
  });
  @override
  Future<Either<Failure, OrderModel>> detail(OrderModel summary) =>
      handleDioRequest(() async {
        if (summary.id == null) return summary;
        final raw = await api.get(
          '${summary.group.endpoint}/${Uri.encodeComponent(summary.id!)}',
        );
        final j = JsonValues.envelope(raw);
        return OrderModel.fromJson(
          {
            if (summary.shortOrder) 'is_short_order': true,
            if (summary.reference != null)
              'reference_number': summary.reference,
            if (summary.vehicleId != null) 'vehicle_id': summary.vehicleId,
            if (summary.id != null) 'id': summary.id,
            ...JsonValues.object(j['order'] ?? j['fuel_order'] ?? j),
          },
          summary.group,
          language(),
        );
      });
}
