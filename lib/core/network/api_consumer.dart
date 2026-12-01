import 'package:dio/dio.dart';

import '../services/session_storage.dart';
import 'end_points.dart';

class ApiConsumer {
  ApiConsumer(this._dio);
  final Dio _dio;
  Future<Object?> get(
    String path, {
    Map<String, dynamic>? query,
    CancelToken? cancelToken,
  }) async => (await _dio.get<Object?>(
    path,
    queryParameters: query,
    cancelToken: cancelToken,
  )).data;
  Future<Object?> post(
    String path, {
    Object? data,
    bool authenticated = true,
    CancelToken? cancelToken,
  }) async => (await _dio.post<Object?>(
    path,
    data: data,
    cancelToken: cancelToken,
    options: Options(extra: {SessionInterceptor.auth: authenticated}),
  )).data;
}

class SessionInterceptor extends Interceptor {
  SessionInterceptor(this.storage, this.language, this.onExpired);
  final SessionStorage storage;
  final String Function() language;
  final void Function() onExpired;
  static const auth = 'requiresAuth';

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final base = Uri.parse(EndPoints.baseUrl);
    if (options.uri.origin != base.origin ||
        !options.uri.path.startsWith(base.path)) {
      handler.reject(
        DioException(requestOptions: options, type: DioExceptionType.cancel),
      );
      return;
    }
    options.headers['Accept-Language'] = language();
    if (options.extra[auth] != false) {
      try {
        final token = await storage.read();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
      } catch (e) {
        handler.reject(DioException(requestOptions: options, error: e));
        return;
      }
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // A delayed 401 must never invalidate a newer sign-in.
    final sent = err.requestOptions.headers['Authorization'];
    try {
      if (err.response?.statusCode == 401 &&
          sent is String &&
          sent.startsWith('Bearer ') &&
          await storage.clearIfCurrent(sent.substring(7))) {
        onExpired();
      }
    } finally {
      handler.next(err);
    }
  }
}
