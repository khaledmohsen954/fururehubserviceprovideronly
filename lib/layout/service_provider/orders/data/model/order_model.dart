import 'package:equatable/equatable.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:futurehube/core/network/end_points.dart';
import 'package:futurehube/core/network/json_values.dart';
import 'package:futurehube/core/utils/app_images.dart';

enum OrderGroup {
  fuel(EndPoints.fuelOrders, AppLocaleKey.fuel, AppImages.fuel),
  product(EndPoints.products, AppLocaleKey.product, AppImages.repair),
  service(EndPoints.services, AppLocaleKey.service, AppImages.wash);

  const OrderGroup(this.endpoint, this.label, this.asset);
  final String endpoint, label, asset;
}

class OrderModel extends Equatable {
  const OrderModel({
    required this.group,
    this.id,
    this.reference,
    this.plate,
    this.fuel,
    this.quantity,
    this.total,
    this.status,
    this.statusLabel,
    this.created,
    this.branchId,
    this.shortOrder = false,
    this.vehicleId,
    this.pumpOutstanding = false,
    this.hasPumpProof = false,
  });
  final OrderGroup group;
  final String? id,
      reference,
      plate,
      fuel,
      status,
      statusLabel,
      branchId,
      vehicleId;
  final num? quantity, total;
  final DateTime? created;
  final bool shortOrder, pumpOutstanding, hasPumpProof;
  factory OrderModel.fromJson(JsonMap j, OrderGroup group, String lang) {
    final v = JsonValues.object(j['vehicle'] ?? j['car']);
    final fuel = JsonValues.object(j['fuel']);
    final status = JsonValues.object(j['status']);
    final number = JsonValues.text(
      v['plate_number'] ?? v['plate_numbers'] ?? j['plate_number'],
    );
    final letters = JsonValues.label(
      v['plate_letters'] ?? j['plate_letters'],
      lang,
    );
    final o = OrderModel(
      group: group,
      id: JsonValues.text(j['id'] ?? j['order_id']),
      reference: JsonValues.text(
        j['reference_number'] ?? j['referance_number'],
      ),
      plate: [?letters, ?number].join(' ').trim(),
      fuel: JsonValues.label(
        j['fuel_name'] ?? fuel['name'] ?? j['fuel_type'],
        lang,
      ),
      quantity: JsonValues.number(j['quantity'] ?? j['liters'] ?? j['litres']),
      total: JsonValues.number(j['total_price'] ?? j['total'] ?? j['amount']),
      status: JsonValues.text(status['id'] ?? j['status_id'] ?? j['status']),
      statusLabel: JsonValues.label(j['status_name'] ?? status['name'], lang),
      created: DateTime.tryParse(
        JsonValues.text(j['created_at'] ?? j['date']) ?? '',
      )?.toLocal(),
      branchId: JsonValues.text(
        j['branch_id'] ?? JsonValues.object(j['branch'])['id'],
      ),
      vehicleId: JsonValues.text(j['vehicle_id'] ?? v['id']),
      hasPumpProof:
          JsonValues.text(j['pump_image'] ?? j['pump_image_url']) != null,
      pumpOutstanding:
          JsonValues.flag(j['requires_pump_image']) &&
          (j['pump_image'] ?? j['pump_image_url']) == null &&
          ([
                'completed',
                'finished',
              ].contains(JsonValues.text(j['status'])?.toLowerCase()) ||
              JsonValues.flag(j['is_completed'])),
      shortOrder:
          JsonValues.flag(j['is_short_order']) ||
          JsonValues.flag(v['is_short_order']),
    );
    if (o.id == null && o.reference == null) throw const FormatException();
    return o;
  }
  bool get isReceived => [status, statusLabel].any(
    (v) => [
      'received',
      'in_progress',
      'in progress',
      'مستلم',
      'تم الاستلام',
      'قيد التنفيذ',
    ].contains(v?.trim().toLowerCase()),
  );
  bool get isCancelled => [status, statusLabel].any(
    (v) => [
      'cancelled',
      'canceled',
      'ملغي',
      'ملغى',
    ].contains(v?.trim().toLowerCase()),
  );
  bool get isPending => status == '0' || status?.toLowerCase() == 'pending';
  @override
  List<Object?> get props => [
    group,
    id,
    reference,
    plate,
    fuel,
    quantity,
    total,
    status,
    statusLabel,
    created,
    branchId,
    shortOrder,
    vehicleId,
    hasPumpProof,
    pumpOutstanding,
  ];
}

class OrderPage extends Equatable {
  const OrderPage(this.orders, this.page, this.hasMore);
  final List<OrderModel> orders;
  final int page;
  final bool hasMore;
  factory OrderPage.fromJson(
    Object? raw,
    OrderGroup group,
    String language,
    int page,
    int limit,
  ) {
    final root = JsonValues.object(raw);
    final container = root['data'] ?? raw;
    final pageData = JsonValues.object(container);
    final meta = JsonValues.object(
      pageData['meta'] ?? root['meta'] ?? pageData,
    );
    final rows = container is List
        ? container
        : pageData['data'] ??
              pageData['orders'] ??
              pageData['fuel_orders'] ??
              pageData['service_orders'];
    if (rows is! List) throw const FormatException();
    final items = rows
        .whereType<Map>()
        .map((j) => OrderModel.fromJson(JsonValues.object(j), group, language))
        .toList();
    final current = JsonValues.number(meta['current_page'])?.toInt() ?? page;
    final last = JsonValues.number(meta['last_page'])?.toInt();
    final more = last != null
        ? current < last
        : pageData.containsKey('next_page_url')
        ? pageData['next_page_url'] != null
        : items.length == limit;
    return OrderPage(items, current, more);
  }
  @override
  List<Object?> get props => [orders, page, hasMore];
}
