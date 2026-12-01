import 'package:dartz/dartz.dart';
import 'package:futurehube/core/error/failure.dart';
import 'package:futurehube/core/network/api_consumer.dart';
import 'package:futurehube/core/network/end_points.dart';
import 'package:futurehube/core/network/handle_dio_request.dart';
import 'package:futurehube/core/network/json_values.dart';

import '../model/branch_model.dart';

abstract interface class BranchesRepo {
  Future<Either<Failure, List<BranchModel>>> assigned();
}

class BranchesRepoImpl implements BranchesRepo {
  BranchesRepoImpl(this.api, this.language);
  final ApiConsumer api;
  final String Function() language;
  @override
  Future<Either<Failure, List<BranchModel>>> assigned() =>
      handleDioRequest(() async {
        final raw = await api.get(EndPoints.branches);
        final d = JsonValues.object(raw)['data'] ?? raw;
        final rows = d is List
            ? d
            : JsonValues.object(d)['branches'] ?? JsonValues.object(d)['data'];
        if (rows is! List) throw const FormatException();
        return rows
            .whereType<Map>()
            .map((r) => BranchModel.fromJson(JsonValues.object(r), language()))
            .toList();
      });
}
