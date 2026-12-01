import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';

import '../error/failure.dart';
import '../locale/app_locale_key.dart';

Future<Either<Failure, T>> handleDioRequest<T>(
  Future<T> Function() action,
) async {
  try {
    return Right(await action());
  } on DioException catch (e) {
    final code = e.response?.statusCode;
    final data = e.response?.data;
    if (code == 401 && e.requestOptions.extra['requiresAuth'] != false) {
      return Left(Failure(AppLocaleKey.unauthorized, statusCode: code));
    }
    if (data is Map &&
        data['message'] is String &&
        (data['message'] as String).trim().isNotEmpty) {
      return Left(
        Failure(data['message'] as String, serverText: true, statusCode: code),
      );
    }
    if (code == 401) {
      return const Left(
        Failure(AppLocaleKey.invalidCredentials, statusCode: 401),
      );
    }
    final key = switch (e.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.sendTimeout => AppLocaleKey.timeout,
      DioExceptionType.connectionError => AppLocaleKey.offline,
      DioExceptionType.cancel => AppLocaleKey.requestCancelled,
      _ => AppLocaleKey.requestFailed,
    };
    return Left(Failure(key, statusCode: code));
  } on Failure catch (e) {
    return Left(e);
  } on FileSystemException {
    return const Left(Failure(AppLocaleKey.evidenceRejected));
  } on PlatformException {
    return const Left(Failure(AppLocaleKey.requestFailed));
  } on FormatException {
    return const Left(Failure(AppLocaleKey.unexpectedResponse));
  }
}
