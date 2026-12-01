import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import '../../layout/global/auth/data/repo/auth_repo.dart';
import '../../layout/global/auth/presentation/cubit/auth_cubit.dart';
import '../../layout/global/settings/presentation/cubit/language_cubit.dart';
import '../network/api_consumer.dart';
import '../network/end_points.dart';
import 'session_storage.dart';

final sl = GetIt.instance;
void configureDependencies({
  required String Function() language,
  required void Function() onExpired,
}) {
  sl.registerLazySingleton<AuthRepo>(() => AuthRepoImpl(sl(), sl(), language));
  sl.registerFactory<AuthCubit>(() => AuthCubit(sl()));
  sl.registerFactory<LanguageCubit>(LanguageCubit.new);
  sl.registerLazySingleton<Connectivity>(Connectivity.new);
  sl.registerLazySingleton<SessionStorage>(
    () => SecureSessionStorage(const FlutterSecureStorage()),
  );
  sl.registerLazySingleton<Dio>(
    () => Dio(
      BaseOptions(
        baseUrl: EndPoints.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        followRedirects: false,
        headers: {'Accept': 'application/json'},
      ),
    )..interceptors.add(SessionInterceptor(sl(), language, onExpired)),
    dispose: (dio) => dio.close(force: true),
  );
  sl.registerLazySingleton<ApiConsumer>(() => ApiConsumer(sl()));
}
