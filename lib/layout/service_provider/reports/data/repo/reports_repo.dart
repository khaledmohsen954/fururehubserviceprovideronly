import 'package:dartz/dartz.dart';
import 'package:futurehube/core/error/failure.dart';
import 'package:futurehube/core/network/api_consumer.dart';
import 'package:futurehube/core/network/handle_dio_request.dart';

import '../model/report_model.dart';

abstract interface class ReportsRepo {
  Future<Either<Failure, ReportPage>> get(
    ReportKind kind,
    DateTime from,
    DateTime to, {
    String? employeeId,
    int page = 1,
  });
}

class ReportsRepoImpl implements ReportsRepo {
  ReportsRepoImpl(this.api, this.language);
  final ApiConsumer api;
  final String Function() language;
  static String isoDay(DateTime date) =>
      date.toIso8601String().split('T').first;
  @override
  Future<Either<Failure, ReportPage>> get(
    ReportKind kind,
    DateTime from,
    DateTime to, {
    String? employeeId,
    int page = 1,
  }) => handleDioRequest(() async {
    // Daily reports and the paginated employee report have distinct date contracts.
    final query = kind == ReportKind.employees
        ? {'from': isoDay(from), 'to': isoDay(to), 'page': page, 'per_page': 20}
        : {
            'date': isoDay(to),
            if (employeeId?.isNotEmpty == true) 'employee_id': employeeId,
          };
    return ReportPage.fromJson(
      await api.get(kind.endpoint, query: query),
      language(),
      kind == ReportKind.employees ? null : to,
      page,
    );
  });
}
