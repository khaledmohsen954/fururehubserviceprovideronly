import 'package:equatable/equatable.dart';

import '../error/failure.dart';

enum RequestStatus { initial, loading, success, failure }

class StatusState<T> extends Equatable {
  const StatusState.initial() : this._(RequestStatus.initial);
  const StatusState.loading() : this._(RequestStatus.loading);
  const StatusState.success(T value)
    : this._(RequestStatus.success, data: value);
  const StatusState.failure(Failure error)
    : this._(RequestStatus.failure, error: error);
  const StatusState._(this.status, {this.data, this.error});
  final RequestStatus status;
  final T? data;
  final Failure? error;
  bool get isLoading => status == RequestStatus.loading;

  @override
  List<Object?> get props => [status, data, error];
}
