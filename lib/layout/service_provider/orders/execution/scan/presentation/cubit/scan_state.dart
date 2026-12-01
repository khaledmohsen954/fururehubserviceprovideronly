part of 'scan_cubit.dart';

class ScanState extends Equatable {
  const ScanState({this.result = const StatusState.initial()});
  final StatusState<ScanResult> result;
  ScanState copyWith({StatusState<ScanResult>? result}) =>
      ScanState(result: result ?? this.result);
  @override
  List<Object?> get props => [result];
}
