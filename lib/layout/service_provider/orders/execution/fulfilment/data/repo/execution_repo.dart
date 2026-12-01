import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:futurehube/core/error/failure.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:futurehube/core/network/api_consumer.dart';
import 'package:futurehube/core/network/end_points.dart';
import 'package:futurehube/core/network/handle_dio_request.dart';
import 'package:futurehube/core/network/json_values.dart';
import 'package:futurehube/core/services/photo_evidence.dart';

import '../../../../data/model/order_model.dart';
import '../model/fuel_draft.dart';

enum OrderAction {
  receive('receive-order'),
  cancel('cancel-order'),
  sendCode('sent-otp-complete-order'),
  complete('complete-order');

  const OrderAction(this.path);
  final String path;
}

class ExecutionRepo {
  ExecutionRepo(this.api, this.language);
  final ApiConsumer api;
  final String Function() language;

  Future<Either<Failure, OrderModel>> create(FuelDraft draft) =>
      handleDioRequest(() async {
        final data = JsonValues.envelope(
          _accepted(await api.post(EndPoints.createFuel, data: draft.toJson())),
        );
        return OrderModel.fromJson(
          {
            ...draft.toJson(),
            if (draft.shortOrder) 'is_short_order': true,
            ...JsonValues.object(data['fuel_order'] ?? data['order'] ?? data),
          },
          OrderGroup.fuel,
          language(),
        );
      });
  Future<Either<Failure, bool>> act(
    OrderModel order,
    OrderAction action, {
    String? otp,
  }) => handleDioRequest(() async {
    if (order.reference == null) throw const Failure(AppLocaleKey.missingRef);
    if (action == OrderAction.complete &&
        (otp == null || !RegExp(r'^[0-9]{6}$').hasMatch(otp))) {
      throw const Failure(AppLocaleKey.otpError);
    }
    _accepted(
      await api.post(
        '${order.group.endpoint}/${action.path}',
        data: {
          'reference_number': order.reference,
          if (action == OrderAction.complete) 'otp': otp,
        },
      ),
    );
    return true;
  });
  static Object? _accepted(Object? result) {
    if (result != null && result != '' && result is! Map) {
      throw const FormatException();
    }
    final root = JsonValues.object(result);
    for (final m in [root, JsonValues.object(root['data'])]) {
      for (final name in ['success', 'status', 'valid', 'is_valid']) {
        if ([false, 'false', 'error', 'failed'].contains(m[name]) ||
            (name != 'status' && [0, '0'].contains(m[name]))) {
          final message = JsonValues.text(m['message'] ?? root['message']);
          throw Failure(
            message ?? AppLocaleKey.evidenceRejected,
            serverText: message != null,
            statusCode: 200,
          );
        }
      }
    }
    return result;
  }

  Future<FormData> _image(
    CapturedPhoto photo, [
    Map<String, dynamic> fields = const {},
  ]) async => FormData.fromMap({
    ...fields,
    'image': await MultipartFile.fromFile(photo.path),
  });
  Future<Either<Failure, String>> meter(
    CapturedPhoto photo,
  ) => handleDioRequest(() async {
    _accepted(await api.post(EndPoints.checkMeter, data: await _image(photo)));
    final data = JsonValues.envelope(
      _accepted(await api.post(EndPoints.readMeter, data: await _image(photo))),
    );
    final reading = JsonValues.text(
      data['odometer'] ??
          data['reading'] ??
          data['meter_number'] ??
          data['odometer_number'] ??
          data['value'] ??
          data['data'],
    );
    if (reading == null ||
        num.tryParse(reading) == null ||
        !num.parse(reading).isFinite ||
        num.parse(reading) < 0) {
      throw const Failure(AppLocaleKey.missingReading);
    }
    return reading;
  });
  Future<Either<Failure, bool>> plate(OrderModel order, CapturedPhoto photo) =>
      handleDioRequest(() async {
        if (order.vehicleId == null) {
          throw const Failure(AppLocaleKey.invalidOrder);
        }
        Future<Object?> upload(String path) async => api.post(
          path,
          data: await _image(photo, {'vehicle_id': order.vehicleId}),
        );
        Object? raw;
        try {
          raw = await upload(EndPoints.readPlate);
        } on DioException catch (e) {
          if (![404, 405].contains(e.response?.statusCode)) rethrow;
          raw = await upload(EndPoints.readPlateAlternative);
        }
        final result = JsonValues.envelope(_accepted(raw));
        final explicit =
            result['is_match'] ??
            result['matched'] ??
            result['match'] ??
            result['is_matching'];
        if (explicit != null) {
          if (JsonValues.flag(explicit)) return true;
          throw const Failure(AppLocaleKey.plateMismatch);
        }
        String normalize(String? v) =>
            (v ?? '').replaceAll(RegExp(r'[\s-]+'), '').toUpperCase();
        final observed = normalize(
          JsonValues.text(result['plate'] ?? result['plate_number']),
        );
        if (observed.isEmpty || observed != normalize(order.plate)) {
          throw const Failure(AppLocaleKey.plateMismatch);
        }
        return true;
      });
  Future<Either<Failure, bool>> pump(String orderId, CapturedPhoto photo) =>
      handleDioRequest(() async {
        final List<int> marked;
        try {
          marked = await photo.timestamped();
        } on Exception {
          throw const Failure(AppLocaleKey.evidenceRejected);
        }
        final rest = {
          'order_id': orderId,
          'image_with_timestamp': MultipartFile.fromBytes(
            marked,
            filename: 'dispenser-utc.png',
            contentType: DioMediaType('image', 'png'),
          ),
        };
        _accepted(
          await api.post(EndPoints.readPump, data: await _image(photo, rest)),
        );
        return true;
      });
}
