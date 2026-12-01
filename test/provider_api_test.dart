import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:futurehube/core/network/api_consumer.dart';
import 'package:futurehube/core/network/end_points.dart';
import 'package:futurehube/layout/service_provider/orders/data/model/order_model.dart';
import 'package:futurehube/layout/service_provider/orders/data/repo/orders_repo.dart';
import 'package:futurehube/layout/service_provider/orders/execution/scan/data/repo/scan_repo.dart';
import 'package:futurehube/layout/service_provider/orders/presentation/cubit/orders_cubit.dart';
import 'package:futurehube/layout/service_provider/reports/data/model/report_model.dart';
import 'package:futurehube/layout/service_provider/reports/data/repo/reports_repo.dart';

import 'auth_test.dart' show jsonBody;
import 'foundation_test.dart' show Adapter;

void main() {
  late Dio dio;
  late ApiConsumer api;
  setUp(() {
    dio = Dio(BaseOptions(baseUrl: EndPoints.baseUrl));
    api = ApiConsumer(dio);
  });
  tearDown(() => dio.close(force: true));
  test(
    'v2 QR sends qr_code and parses a short vehicle with multiple drivers',
    () async {
      dio.httpClientAdapter = Adapter((r) {
        expect(r.path, EndPoints.scanCode);
        expect(r.data, {'qr_code': 'fixture-qr'});
        return jsonBody({
          'data': {
            'type': 'vehicle',
            'vehicle': {'id': 5, 'is_short_order': '1', 'plate_number': '1234'},
            'drivers': [
              {'id': 8},
              {'id': 9},
            ],
            'fuel_info': {'id': 2, 'name': '91'},
          },
        }, 200);
      });
      final v = (await ScanRepoImpl(api, () => 'ar').resolve(' fixture-qr '))
          .fold((f) => throw StateError(f.errMessage), (v) => v);
      expect(v.shortOrder, isTrue);
      expect(v.drivers.length, 2);
      expect(v.fuels.single['id'], 2);
    },
  );
  test('existing fuel order scans open the order identity', () async {
    dio.httpClientAdapter = Adapter(
      (r) => jsonBody({
        'type': 'fuel_order',
        'data': {
          'order': {'id': 18, 'reference_number': 'FH-18'},
        },
      }, 200),
    );
    final s = await ScanRepoImpl(api, () => 'ar').resolve('fixture');
    expect(s.fold((_) => null, (v) => v.order?.id), '18');
  });
  test(
    'orders request the selected group and merge overlapping pages once',
    () async {
      dio.httpClientAdapter = Adapter((r) {
        expect(r.path, EndPoints.products);
        final next = r.queryParameters['page'] == 2;
        return jsonBody({
          'data': {
            'data': [
              if (!next) {'id': 1},
              {'id': 2},
              if (next) {'id': 3},
            ],
            'current_page': next ? 2 : 1,
            'last_page': 2,
          },
        }, 200);
      });
      final cubit = OrdersCubit(OrdersRepoImpl(api, () => 'en'));
      await cubit.refresh(group: OrderGroup.product);
      await cubit.nextPage();
      expect(cubit.state.rows.data!.orders.map((o) => o.id), ['1', '2', '3']);
      expect(cubit.state.rows.data!.hasMore, isFalse);
      await cubit.close();
    },
  );
  test(
    'reports use daily employee filters and period report parameters',
    () async {
      final repo = ReportsRepoImpl(api, () => 'en');
      final start = DateTime(2026, 9, 1), end = DateTime(2026, 9, 4);
      dio.httpClientAdapter = Adapter((r) {
        expect(r.path, EndPoints.fuelDayReport);
        expect(r.queryParameters, {'date': '2026-09-04', 'employee_id': '7'});
        return jsonBody({
          'data': [
            {'fuel_name': '91', 'total_quantity': 3, 'total_price': 6.54},
          ],
        }, 200);
      });
      final day = await repo.get(ReportKind.fuel, start, end, employeeId: '7');
      expect(day.fold((_) => null, (r) => r.rows.single.total), 6.54);
      dio.httpClientAdapter = Adapter((r) {
        expect(r.path, EndPoints.employeeReport);
        expect(r.queryParameters, {
          'from': '2026-09-01',
          'to': '2026-09-04',
          'page': 1,
          'per_page': 20,
        });
        return jsonBody({'data': []}, 200);
      });
      expect(
        (await repo.get(ReportKind.employees, start, end)).isRight(),
        isTrue,
      );
    },
  );
  test('malformed list is a failure, not a valid empty list', () async {
    dio.httpClientAdapter = Adapter(
      (r) => jsonBody({
        'data': {'message': 'unexpected'},
      }, 200),
    );
    expect(
      (await OrdersRepoImpl(api, () => 'en').list(OrderGroup.fuel)).isLeft(),
      isTrue,
    );
  });
}
