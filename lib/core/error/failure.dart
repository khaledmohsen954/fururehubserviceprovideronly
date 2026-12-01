import 'package:equatable/equatable.dart';

class Failure extends Equatable {
  const Failure(this.errMessage, {this.serverText = false, this.statusCode});
  final String errMessage;
  final bool serverText;
  final int? statusCode;

  @override
  List<Object?> get props => [errMessage, serverText, statusCode];
}
