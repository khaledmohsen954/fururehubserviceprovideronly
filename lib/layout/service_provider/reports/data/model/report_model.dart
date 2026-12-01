import 'package:equatable/equatable.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:futurehube/core/network/end_points.dart';
import 'package:futurehube/core/network/json_values.dart';

enum ReportKind {
  fuel(AppLocaleKey.dailyFuel, EndPoints.fuelDayReport),
  service(AppLocaleKey.dailyService, EndPoints.serviceDayReport),
  employees(AppLocaleKey.employeeReport, EndPoints.employeeReport);

  const ReportKind(this.label, this.endpoint);
  final String label, endpoint;
}

enum Period {
  day(AppLocaleKey.day),
  week(AppLocaleKey.week),
  month(AppLocaleKey.month),
  custom(AppLocaleKey.custom);

  const Period(this.label);
  final String label;
}

class ReportRow extends Equatable {
  const ReportRow({
    this.date,
    this.name,
    this.count,
    this.quantity,
    this.total,
  });
  final DateTime? date;
  final String? name;
  final num? count, quantity, total;
  factory ReportRow.fromJson(JsonMap j, String language, {DateTime? date}) {
    final row = ReportRow(
      date:
          DateTime.tryParse(JsonValues.text(j['date'] ?? j['created_at']) ?? '')
              ?.toLocal() ??
          date,
      name: JsonValues.label(
        j['employee_name'] ??
            j['employee'] ??
            j['fuel_name'] ??
            j['fuel'] ??
            j['service_name'] ??
            j['name'],
        language,
      ),
      count: JsonValues.number(
        j['orders_count'] ??
            j['order_count'] ??
            j['count'] ??
            j['total_orders'],
      ),
      quantity: JsonValues.number(
        j['total_quantity'] ?? j['total_liters'] ?? j['quantity'],
      ),
      total: JsonValues.number(
        j['total_price'] ?? j['total_amount'] ?? j['amount'],
      ),
    );
    if (row.count == null && row.quantity == null && row.total == null) {
      throw const FormatException();
    }
    return row;
  }
  @override
  List<Object?> get props => [date, name, count, quantity, total];
}

class ReportPage extends Equatable {
  const ReportPage(this.rows, this.page, this.hasMore);
  final List<ReportRow> rows;
  final int page;
  final bool hasMore;
  factory ReportPage.fromJson(
    Object? raw,
    String language,
    DateTime? day,
    int page,
  ) {
    final root = JsonValues.object(raw);
    final d = root['data'] ?? raw;
    final map = JsonValues.object(d);
    final list = d is List
        ? d
        : map['data'] ??
              map['report'] ??
              map['reports'] ??
              map['orders'] ??
              map['fuel_orders'] ??
              map['service_orders'];
    if (list == null && map.isEmpty && d is! Map) throw const FormatException();
    final rows = <ReportRow>[];
    void add(Object? value, DateTime? date) {
      if (value is List) {
        for (final entry in value) {
          add(entry, date);
        }
        return;
      }
      final j = JsonValues.object(value);
      final nested = j['employees'] ?? j['items'] ?? j['orders'];
      if (nested is List) {
        add(
          nested,
          DateTime.tryParse(JsonValues.text(j['date']) ?? '') ?? date,
        );
      } else if (j.isNotEmpty) {
        rows.add(ReportRow.fromJson(j, language, date: date));
      }
    }

    add(list ?? map, day);
    final meta = JsonValues.object(map['meta'] ?? root['meta'] ?? map);
    final current = JsonValues.number(meta['current_page'])?.toInt() ?? page;
    final last = JsonValues.number(meta['last_page']);
    return ReportPage(
      rows,
      current,
      last != null ? current < last : map['next_page_url'] != null,
    );
  }
  @override
  List<Object?> get props => [rows, page, hasMore];
}
