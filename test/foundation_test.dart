import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:futurehube/core/network/api_consumer.dart';
import 'package:futurehube/core/network/end_points.dart';
import 'package:futurehube/core/network/handle_dio_request.dart';
import 'package:futurehube/core/services/session_storage.dart';
import 'package:futurehube/core/utils/validators.dart';

class MemorySession implements SessionStorage {
  String? token = 'test-only-token';
  @override
  Future<String?> read() async => token;
  @override
  Future<void> save(String v) async {
    token = v;
  }

  @override
  Future<void> clear() async {
    token = null;
  }

  @override
  Future<bool> clearIfCurrent(String v) async {
    if (token != v) return false;
    await clear();
    return true;
  }
}

class Adapter implements HttpClientAdapter {
  Adapter(this.respond);
  final ResponseBody Function(RequestOptions) respond;
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => respond(options);
  @override
  void close({bool force = false}) {}
}

void main() {
  test('all translations have the same non-empty keys', () {
    Map<String, dynamic> read(String code) =>
        jsonDecode(File('i18n/$code.json').readAsStringSync());
    final english = read('en');
    for (final lang in ['ar', 'ur']) {
      final values = read(lang);
      expect(values.keys.toSet(), english.keys.toSet());
      expect(
        values.values.every((v) => v is String && v.trim().isNotEmpty),
        isTrue,
      );
    }
  });
  test('validation accepts local digits and rejects incomplete codes', () {
    expect(Validators.saudiMobile('٠٥١٢٣٤٥٦٧٨'), isTrue);
    expect(Validators.otp('۱۲۳۴۵۶'), isTrue);
    expect(Validators.otp('12345'), isFalse);
    expect(Validators.digits('۳٫۵'), '3.5');
  });
  test(
    'current 401 expires token while stale 401 preserves replacement',
    () async {
      for (final replace in [false, true]) {
        final storage = MemorySession();
        var expired = 0;
        final dio = Dio(BaseOptions(baseUrl: EndPoints.baseUrl))
          ..interceptors.add(
            SessionInterceptor(storage, () => 'ar', () => expired++),
          );
        dio.httpClientAdapter = Adapter((req) {
          expect(req.headers['Authorization'], 'Bearer test-only-token');
          expect(req.headers['Accept-Language'], 'ar');
          if (replace) storage.token = 'new-test-token';
          return ResponseBody.fromString('{}', 401);
        });
        final result = await handleDioRequest(
          () => ApiConsumer(dio).get(EndPoints.profile),
        );
        expect(
          result.fold((l) => l.errMessage, (_) => ''),
          AppLocaleKey.unauthorized,
        );
        expect(expired, replace ? 0 : 1);
        expect(storage.token, replace ? 'new-test-token' : null);
        dio.close();
      }
    },
  );
  test('public requests omit tokens and other origins are rejected', () async {
    var count = 0;
    final dio = Dio(
      BaseOptions(baseUrl: EndPoints.baseUrl),
    )..interceptors.add(SessionInterceptor(MemorySession(), () => 'en', () {}));
    dio.httpClientAdapter = Adapter((request) {
      count++;
      expect(request.headers.containsKey('Authorization'), isFalse);
      return ResponseBody.fromString('{}', 200);
    });
    final api = ApiConsumer(dio);
    await api.post(EndPoints.login, authenticated: false);
    final r = await handleDioRequest(
      () => api.get('https://example.invalid/outside'),
    );
    expect(r.isLeft(), isTrue);
    expect(count, 1);
    dio.close();
  });
}
