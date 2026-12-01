import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:futurehube/core/network/api_consumer.dart';
import 'package:futurehube/core/network/end_points.dart';
import 'package:futurehube/layout/global/auth/data/repo/auth_repo.dart';
import 'package:futurehube/layout/global/auth/presentation/cubit/auth_cubit.dart';

import 'foundation_test.dart' show Adapter, MemorySession;

ResponseBody jsonBody(Object data, int status) => ResponseBody.fromString(
  jsonEncode(data),
  status,
  headers: {
    'content-type': ['application/json'],
  },
);
void main() {
  late MemorySession storage;
  late Dio dio;
  late AuthRepo repo;
  late AuthCubit cubit;
  setUp(() {
    storage = MemorySession()..token = null;
    dio = Dio(BaseOptions(baseUrl: EndPoints.baseUrl))
      ..interceptors.add(SessionInterceptor(storage, () => 'ar', () {}));
    repo = AuthRepoImpl(ApiConsumer(dio), storage, () => 'ar');
    cubit = AuthCubit(repo);
  });
  tearDown(() async {
    await cubit.close();
    dio.close(force: true);
  });
  test(
    'sign-in uses v2 payload, stores token and loads authenticated employee',
    () async {
      final calls = <String>[];
      dio.httpClientAdapter = Adapter((r) {
        calls.add(r.path);
        if (r.path == EndPoints.login) {
          expect(r.method, 'POST');
          expect(r.headers['Authorization'], isNull);
          expect(r.data, {
            'mobile': '0500000000',
            'password': 'unit-test-only',
          });
          return jsonBody({
            'data': {'token': 'fixture-token'},
          }, 200);
        }
        expect(r.headers['Authorization'], 'Bearer fixture-token');
        return jsonBody({
          'data': {'id': 1, 'name': 'Attendant'},
        }, 200);
      });
      var ready = false;
      await cubit.login(
        '0500000000',
        'unit-test-only',
        onReady: () => ready = true,
      );
      expect(ready, isTrue);
      expect(calls, [EndPoints.login, EndPoints.profile]);
      expect(repo.current?.name, 'Attendant');
    },
  );
  test(
    'multi-account sign-in only submits a puncher id after a choice',
    () async {
      dio.httpClientAdapter = Adapter((r) {
        if (r.path == EndPoints.profile) {
          return jsonBody({
            'data': {'id': 7},
          }, 200);
        }
        if (r.data['puncher_id'] == null) {
          return jsonBody({
            'data': {
              'punchers': [
                {'id': 3, 'name': 'Station A'},
              ],
            },
          }, 200);
        }
        expect(r.data['puncher_id'], '3');
        return jsonBody({
          'data': {'token': 'fixture-token'},
        }, 200);
      });
      var ready = false;
      await cubit.login('0500000000', 'test', onReady: () => ready = true);
      expect(ready, isFalse);
      expect(cubit.state.accounts.single.id, '3');
      expect(storage.token, isNull);
      await cubit.login(
        '0500000000',
        'test',
        puncherId: '3',
        onReady: () => ready = true,
      );
      expect(ready, isTrue);
    },
  );
  test('missing token restores as guest without making a request', () async {
    dio.httpClientAdapter = Adapter(
      (_) => throw StateError('Unexpected request'),
    );
    bool? signedIn;
    await cubit.restore(onReady: (v) => signedIn = v);
    expect(signedIn, isFalse);
  });
  test(
    'profile retry reuses the token without a second password submission',
    () async {
      var logins = 0, profiles = 0;
      dio.httpClientAdapter = Adapter((r) {
        if (r.path == EndPoints.login) {
          logins++;
          return jsonBody({
            'data': {'token': 'fixture-token'},
          }, 200);
        }
        profiles++;
        return profiles == 1
            ? jsonBody({}, 503)
            : jsonBody({
                'data': {'id': 4, 'mobile': '0500000000'},
              }, 200);
      });
      var ready = false;
      await cubit.login('0500000000', 'test', onReady: () => ready = true);
      expect(cubit.state.session.error, isNotNull);
      expect(ready, isFalse);
      await cubit.loadAfterLogin(() => ready = true);
      expect(ready, isTrue);
      expect(logins, 1);
      expect(profiles, 2);
    },
  );
  test('existing session restores profile and logout removes persisted credentials', () async {
    storage.token = 'existing';
    dio.httpClientAdapter = Adapter(
      (r) => r.path == EndPoints.logout
          ? jsonBody({}, 200)
          : jsonBody({
              'data': {'id': 5},
            }, 200),
    );
    bool? signedIn;
    await cubit.restore(onReady: (v) => signedIn = v);
    expect(signedIn, isTrue);
    await cubit.logout(() => signedIn = false);
    expect(storage.token, isNull);
    expect(repo.current, isNull);
    expect(signedIn, isFalse);
  });
  test('malformed login and invalid password never grant access', () async {
    for (final status in [200, 401]) {
      dio.httpClientAdapter = Adapter((_) => jsonBody({'data': {}}, status));
      await cubit.login(
        '0500000000',
        'fixture',
        onReady: () => fail('Unexpected authentication'),
      );
      expect(cubit.state.login.error, isNotNull);
      expect(storage.token, isNull);
    }
  });
}
