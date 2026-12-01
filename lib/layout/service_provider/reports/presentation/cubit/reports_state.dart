part of 'reports_cubit.dart';

class ReportsState extends Equatable {
  const ReportsState({
    required this.from,
    required this.to,
    this.kind = ReportKind.fuel,
    this.period = Period.day,
    this.data = const StatusState.initial(),
    this.more = const StatusState.initial(),
    this.employeeId = '',
  });
  final DateTime from, to;
  final ReportKind kind;
  final Period period;
  final String employeeId;
  final StatusState<ReportPage> data;
  final StatusState<bool> more;
  ReportsState copyWith({
    DateTime? from,
    DateTime? to,
    ReportKind? kind,
    Period? period,
    String? employeeId,
    StatusState<ReportPage>? data,
    StatusState<bool>? more,
  }) => ReportsState(
    from: from ?? this.from,
    to: to ?? this.to,
    kind: kind ?? this.kind,
    period: period ?? this.period,
    employeeId: employeeId ?? this.employeeId,
    data: data ?? this.data,
    more: more ?? this.more,
  );
  @override
  List<Object?> get props => [from, to, kind, period, employeeId, data, more];
}
