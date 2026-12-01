import 'package:dartz/dartz.dart';
import 'package:futurehube/core/error/failure.dart';
import 'package:futurehube/core/network/api_consumer.dart';
import 'package:futurehube/core/network/end_points.dart';
import 'package:futurehube/core/network/handle_dio_request.dart';
import 'package:futurehube/core/services/session_storage.dart';

import '../model/auth_model.dart';

abstract interface class AuthRepo {
  Future<Either<Failure, ProviderProfile?>> restore();
  Future<Either<Failure, AuthReply>> login(
    String mobile,
    String password, {
    String? puncherId,
  });
  Future<Either<Failure, ProviderProfile>> profile();
  Future<Either<Failure, Unit>> logout();
  ProviderProfile? get current;
  void forgetProfile();
}

class AuthRepoImpl implements AuthRepo {
  AuthRepoImpl(this.api, this.storage, this.language);
  final ApiConsumer api;
  final SessionStorage storage;
  final String Function() language;

  @override
  ProviderProfile? current;

  @override
  void forgetProfile() {
    current = null;
  }

  Future<ProviderProfile> _loadProfile() async {
    final value = ProviderProfile.fromJson(
      await api.get(EndPoints.profile),
      language(),
    );
    current = value;
    return value;
  }

  @override
  Future<Either<Failure, ProviderProfile?>> restore() =>
      handleDioRequest(() async {
        if ((await storage.read())?.isNotEmpty != true) {
          forgetProfile();
          return null;
        }
        // Keep the token on transient failures so an offline restart can be retried.
        return _loadProfile();
      });

  @override
  Future<Either<Failure, AuthReply>> login(
    String mobile,
    String password, {
    String? puncherId,
  }) => handleDioRequest(() async {
    final reply = AuthReply.fromJson(
      await api.post(
        EndPoints.login,
        authenticated: false,
        data: {
          'mobile': mobile,
          'password': password,
          'puncher_id': ?puncherId,
        },
      ),
      language(),
    );
    if (reply.token != null) {
      await storage.save(reply.token!);
      forgetProfile();
    }
    return reply;
  });

  @override
  Future<Either<Failure, ProviderProfile>> profile() =>
      handleDioRequest(_loadProfile);

  @override
  Future<Either<Failure, Unit>> logout() => handleDioRequest(() async {
    // Revocation is best effort offline. Local sign-out must clear the device token.
    await handleDioRequest(() => api.post(EndPoints.logout));
    await storage.clear();
    forgetProfile();
    return unit;
  });
}
