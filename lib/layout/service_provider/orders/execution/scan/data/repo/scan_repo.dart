import 'package:dartz/dartz.dart';
import 'package:futurehube/core/error/failure.dart';
import 'package:futurehube/core/network/api_consumer.dart';
import 'package:futurehube/core/network/end_points.dart';
import 'package:futurehube/core/network/handle_dio_request.dart';

import '../model/scan_result.dart';

abstract interface class ScanRepo {
  Future<Either<Failure, ScanResult>> resolve(
    String code, {
    bool vehicleOnly = false,
  });
}

class ScanRepoImpl implements ScanRepo {
  ScanRepoImpl(this.api, this.lang);
  final ApiConsumer api;
  final String Function() lang;
  @override
  Future<Either<Failure, ScanResult>> resolve(
    String code, {
    bool vehicleOnly = false,
  }) => handleDioRequest(() async {
    // v2 accepts the same qr_code field for a camera scan and a manually entered code.
    return ScanResult.fromJson(
      await api.post(
        vehicleOnly ? EndPoints.scanVehicle : EndPoints.scanCode,
        data: {'qr_code': code.trim()},
      ),
      lang(),
    );
  });
}
