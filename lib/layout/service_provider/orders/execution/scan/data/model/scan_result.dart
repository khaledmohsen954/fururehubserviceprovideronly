import 'package:equatable/equatable.dart';
import 'package:futurehube/core/network/json_values.dart';

import '../../../../data/model/order_model.dart';

class ScanResult extends Equatable {
  const ScanResult({
    this.order,
    this.vehicle,
    this.drivers = const [],
    this.fuels = const [],
    this.shortOrder = false,
  });
  final OrderModel? order;
  final JsonMap? vehicle;
  final List<JsonMap> drivers, fuels;
  final bool shortOrder;
  factory ScanResult.fromJson(Object? raw, String lang) {
    final root = JsonValues.object(raw), data = JsonValues.envelope(raw);
    final v = JsonValues.object(data['vehicle']);
    final type = JsonValues.text(data['type'] ?? root['type']);
    final payload = data['fuel_order'] ?? data['order'];
    final isShort = [
      root,
      data,
      v,
      JsonValues.object(payload),
    ].any((m) => JsonValues.flag(m['is_short_order']));
    if (type == 'fuel_order' || payload != null) {
      return ScanResult(
        order: OrderModel.fromJson(
          {
            ...JsonValues.object(payload ?? data),
            if (isShort) 'is_short_order': true,
          },
          OrderGroup.fuel,
          lang,
        ),
        shortOrder: isShort,
      );
    }
    if (type != 'vehicle' && v.isEmpty) throw const FormatException();
    final fuel =
        data['fuel_info'] ?? v['fuel_info'] ?? data['fuels'] ?? v['fuels'];
    return ScanResult(
      vehicle: {...data, ...v},
      drivers: JsonValues.rows(data['drivers'] ?? v['drivers']),
      fuels: fuel is Map && fuel['data'] == null
          ? [JsonValues.object(fuel)]
          : JsonValues.rows(fuel),
      shortOrder: isShort,
    );
  }
  @override
  List<Object?> get props => [order, vehicle, drivers, fuels, shortOrder];
}
