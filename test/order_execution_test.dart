import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:futurehube/core/network/api_consumer.dart';
import 'package:futurehube/core/network/end_points.dart';
import 'package:futurehube/core/services/photo_evidence.dart';
import 'package:futurehube/layout/service_provider/orders/data/model/order_model.dart';
import 'package:futurehube/layout/service_provider/orders/execution/fulfilment/data/model/fuel_draft.dart';
import 'package:futurehube/layout/service_provider/orders/execution/fulfilment/data/repo/execution_repo.dart';
import 'package:futurehube/layout/service_provider/orders/execution/fulfilment/data/repo/pump_journal.dart';
import 'package:futurehube/layout/service_provider/orders/execution/fulfilment/presentation/cubit/create_fuel_cubit.dart';
import 'package:futurehube/layout/service_provider/orders/execution/fulfilment/presentation/cubit/fulfilment_cubit.dart';
import 'package:futurehube/layout/service_provider/orders/execution/scan/data/repo/scan_repo.dart';

import 'auth_test.dart' show jsonBody;
import 'foundation_test.dart' show Adapter;

class MemoryPumpJournal implements PumpJournal {
  final ids = <String>{};
  @override
  Future<bool> pending(String id) async => ids.contains(id);
  @override
  Future<void> remember(String id) async {
    ids.add(id);
  }

  @override
  Future<void> clear(String id) async {
    ids.remove(id);
  }
}

class FixturePhoto extends CapturedPhoto {
  FixturePhoto(String path) : super(path, DateTime.utc(2026, 1, 1));
  @override
  Future<Uint8List> timestamped() async => Uint8List.fromList([3, 4, 5]);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'timestamp export leaves the capture intact and embeds the capture time',
    () async {
      final font = FontLoader('Cairo')
        ..addFont(rootBundle.load('assets/fonts/Cairo.ttf'));
      await font.load();
      final file = File('assets/design/fuel.png');
      final original = await file.readAsBytes();
      final first = await CapturedPhoto(
        file.path,
        DateTime.utc(2026, 1, 1),
      ).timestamped();
      final second = await CapturedPhoto(
        file.path,
        DateTime.utc(2026, 1, 2),
      ).timestamped();
      expect(first.sublist(0, 8), [137, 80, 78, 71, 13, 10, 26, 10]);
      expect(first, isNot(orderedEquals(second)));
      expect(await file.readAsBytes(), orderedEquals(original));
    },
  );
  late Dio dio;
  late ExecutionRepo repo;
  late MemoryPumpJournal journal;
  const fuel = OrderModel(
    group: OrderGroup.fuel,
    id: '8',
    reference: 'R8',
    vehicleId: '9',
    status: '0',
  );
  const draft = FuelDraft('9', '7', '3', FuelQuote(1000, 2180));
  setUp(() {
    dio = Dio(BaseOptions(baseUrl: EndPoints.baseUrl));
    repo = ExecutionRepo(ApiConsumer(dio), () => 'en');
    journal = MemoryPumpJournal();
  });
  tearDown(() => dio.close(force: true));
  test('two decimal quotes support Arabic digits, direction changes and decimal ties', () {
    expect(FuelQuote.calculate('١٠٫٠٠', 2.18, byLitres: true)?.total, '21.80');
    expect(
      FuelQuote.calculate('۲۱٫۸۰', 2.18, byLitres: false)?.quantity,
      '10.00',
    );
    expect(FuelQuote.calculate('0.50', 1.15, byLitres: true)?.total, '0.58');
    for (final v in ['0', '-2', '2.333', '1e8']) {
      expect(FuelQuote.calculate(v, 2, byLitres: true), isNull);
    }
  });
  test('double submit creates once, preserves identity, and sends exactly the v2 fields', () async {
    var calls = 0;
    dio.httpClientAdapter = Adapter((r) {
      calls++;
      expect(r.path, EndPoints.createFuel);
      expect(r.data, {
        'vehicle_id': '9',
        'driver_id': '7',
        'fuel_id': '3',
        'quantity': '10.00',
        'total_price': '21.80',
      });
      return jsonBody({
        'data': {
          'order': {'id': 8, 'reference_number': 'R8'},
        },
      }, 201);
    });
    final c = CreateFuelCubit(repo);
    await Future.wait([c.submit(draft), c.submit(draft)]);
    await c.submit(draft);
    expect(calls, 1);
    expect(c.state.create.data?.reference, 'R8');
    await c.close();
  });
  test('ambiguous create result requires review before retry', () async {
    var calls = 0;
    dio.httpClientAdapter = Adapter((r) {
      calls++;
      return jsonBody({'success': true}, 200);
    });
    final c = CreateFuelCubit(repo);
    await c.submit(draft);
    await c.submit(draft);
    expect(c.state.review, isTrue);
    expect(calls, 1);
    await c.close();
  });
  test(
    'all three groups use their own receive, cancel, OTP and complete paths',
    () async {
      for (final group in OrderGroup.values) {
        final o = OrderModel(group: group, id: '1', reference: 'R');
        for (final action in OrderAction.values) {
          dio.httpClientAdapter = Adapter((r) {
            expect(r.path, '${group.endpoint}/${action.path}');
            expect(r.data, {
              'reference_number': 'R',
              if (action == OrderAction.complete) 'otp': '012345',
            });
            return jsonBody({'success': true}, 200);
          });
          expect(
            (await repo.act(
              o,
              action,
              otp: action == OrderAction.complete ? '012345' : null,
            )).isRight(),
            isTrue,
          );
        }
      }
    },
  );
  test('failed plate does not advance; OTP gates completion; pump retry survives reopening', () async {
    final dir = await Directory.systemTemp.createTemp();
    final path = '${dir.path}/photo.jpg';
    await File(path).writeAsBytes([1, 2]);
    addTearDown(() => dir.delete(recursive: true));
    final photo = FixturePhoto(path);
    final calls = <String>[];
    var match = false, allowPump = false;
    var now = DateTime.utc(2026);
    dio.httpClientAdapter = Adapter((r) {
      calls.add(r.path);
      if (r.path == EndPoints.readPlate) {
        final form = r.data as FormData;
        expect(form.fields.single.value, '9');
        expect(form.files.single.key, 'image');
        return jsonBody({
          'success': true,
          'data': {'matched': match},
        }, 200);
      }
      if (r.path == EndPoints.readPump) {
        final form = r.data as FormData;
        expect(form.fields.single.value, '8');
        expect(form.files.map((e) => e.key).toSet(), {
          'image',
          'image_with_timestamp',
        });
        return jsonBody({'success': allowPump}, allowPump ? 200 : 422);
      }
      if (r.path.endsWith('/complete-order')) {
        expect(r.data, {'reference_number': 'R8', 'otp': '012345'});
      }
      return jsonBody({'success': true}, 200);
    });
    final c = FulfilmentCubit(repo, journal, fuel, clock: () => now);
    await c.initialize();
    await c.receive();
    await c.verifyPlate(photo);
    expect(c.state.step, FulfilStep.plate);
    await c.sendCode();
    await c.complete('012345');
    expect(calls.length, 2);
    match = true;
    await c.verifyPlate(photo);
    expect(c.state.step, FulfilStep.code);
    await c.sendCode();
    await c.sendCode();
    expect(
      calls.where((s) => s.endsWith('/sent-otp-complete-order')).length,
      1,
    );
    now = now.add(const Duration(minutes: 2));
    await c.sendCode();
    await c.complete('١٢');
    expect(c.state.step, FulfilStep.code);
    await Future.wait([c.complete('٠١٢٣٤٥'), c.complete('٠١٢٣٤٥')]);
    expect(c.state.step, FulfilStep.pump);
    await c.upload(photo);
    expect(c.state.step, FulfilStep.pump);
    expect(journal.ids, {'8'});
    await c.close();
    final reopened = FulfilmentCubit(repo, journal, fuel);
    await reopened.initialize();
    expect(reopened.state.step, FulfilStep.pump);
    allowPump = true;
    await reopened.upload(photo);
    expect(reopened.state.step, FulfilStep.completed);
    expect(journal.ids, isEmpty);
    expect(calls.where((s) => s.endsWith('/complete-order')).length, 1);
    await reopened.close();
  });
  test(
    'unverified short order cannot send an OTP-free completion or a pump',
    () async {
      final calls = <String>[];
      dio.httpClientAdapter = Adapter((r) {
        calls.add(r.path);
        return jsonBody({}, 200);
      });
      const short = OrderModel(
        group: OrderGroup.fuel,
        id: '8',
        reference: 'R8',
        status: 'received',
        shortOrder: true,
      );
      final c = FulfilmentCubit(repo, journal, short);
      await c.initialize();
      expect(c.state.step, FulfilStep.shortOrder);
      await c.sendCode();
      await c.complete('123456');
      expect(calls, isEmpty);
      await c.close();
    },
  );
  test(
    'vehicle-only scan and both meter endpoints use their documented keys',
    () async {
      final dir = await Directory.systemTemp.createTemp();
      addTearDown(() => dir.delete(recursive: true));
      final photo = File('${dir.path}/photo.jpg');
      await photo.writeAsBytes([1]);
      final calls = <String>[];
      dio.httpClientAdapter = Adapter((r) {
        calls.add(r.path);
        if (r.path == EndPoints.scanVehicle) {
          expect(r.data, {'qr_code': 'V'});
          return jsonBody({
            'data': {
              'vehicle': {'id': 1},
            },
          }, 200);
        }
        expect((r.data as FormData).files.single.key, 'image');
        return jsonBody({
          'data': {'reading': 33002},
        }, 200);
      });
      await ScanRepoImpl(
        ApiConsumer(dio),
        () => 'en',
      ).resolve('V', vehicleOnly: true);
      final result = await repo.meter(FixturePhoto(photo.path));
      expect(result.fold((_) => null, (v) => v), '33002');
      expect(calls, [
        EndPoints.scanVehicle,
        EndPoints.checkMeter,
        EndPoints.readMeter,
      ]);
    },
  );
  test('plate fallback is limited to an unavailable endpoint', () async {
    final dir = await Directory.systemTemp.createTemp();
    addTearDown(() => dir.delete(recursive: true));
    final path = '${dir.path}/photo.jpg';
    await File(path).writeAsBytes([1]);
    final calls = <String>[];
    dio.httpClientAdapter = Adapter((r) {
      calls.add(r.path);
      return r.path == EndPoints.readPlate
          ? jsonBody({}, 404)
          : jsonBody({
              'data': {'is_match': true},
            }, 200);
    });
    expect((await repo.plate(fuel, FixturePhoto(path))).isRight(), isTrue);
    expect(calls, [EndPoints.readPlate, EndPoints.readPlateAlternative]);
  });
}
