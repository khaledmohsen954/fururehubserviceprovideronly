import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import '../../layout/global/auth/data/repo/auth_repo.dart';
import '../../layout/global/auth/presentation/cubit/auth_cubit.dart';
import '../../layout/global/settings/presentation/cubit/language_cubit.dart';
import '../../layout/service_provider/home/data/repo/branches_repo.dart';
import '../../layout/service_provider/home/presentation/cubit/home_cubit.dart';
import '../../layout/service_provider/orders/data/model/order_model.dart';
import '../../layout/service_provider/orders/data/repo/orders_repo.dart';
import '../../layout/service_provider/orders/execution/fulfilment/data/repo/execution_repo.dart';
import '../../layout/service_provider/orders/execution/fulfilment/data/repo/pump_journal.dart';
import '../../layout/service_provider/orders/execution/fulfilment/presentation/cubit/create_fuel_cubit.dart';
import '../../layout/service_provider/orders/execution/fulfilment/presentation/cubit/fulfilment_cubit.dart';
import '../../layout/service_provider/orders/execution/scan/data/repo/scan_repo.dart';
import '../../layout/service_provider/orders/execution/scan/presentation/cubit/scan_cubit.dart';
import '../../layout/service_provider/orders/presentation/cubit/order_details_cubit.dart';
import '../../layout/service_provider/orders/presentation/cubit/orders_cubit.dart';
import '../../layout/service_provider/reports/data/repo/reports_repo.dart';
import '../../layout/service_provider/reports/presentation/cubit/reports_cubit.dart';
import '../../layout/service_provider/service_provider_bottom_nav/presentation/cubit/tab_cubit.dart';
import '../network/api_consumer.dart';
import '../network/end_points.dart';
import 'session_storage.dart';

final sl = GetIt.instance;
void configureDependencies({
  required String Function() language,
  required void Function() onExpired,
}) {
  sl.registerLazySingleton<BranchesRepo>(
    () => BranchesRepoImpl(sl(), language),
  );
  sl.registerLazySingleton<OrdersRepo>(() => OrdersRepoImpl(sl(), language));
  sl.registerLazySingleton<ReportsRepo>(() => ReportsRepoImpl(sl(), language));
  sl.registerFactory<HomeCubit>(() => HomeCubit(sl(), sl()));
  sl.registerLazySingleton<ExecutionRepo>(() => ExecutionRepo(sl(), language));
  sl.registerFactory<CreateFuelCubit>(() => CreateFuelCubit(sl()));
  sl.registerFactory<PumpJournal>(() {
    final user = sl<AuthRepo>().current!;
    return SecurePumpJournal(
      const FlutterSecureStorage(),
      user.id ?? user.phone ?? user.name!,
    );
  });
  sl.registerFactoryParam<FulfilmentCubit, OrderModel, void>(
    (order, _) => FulfilmentCubit(sl(), sl(), order),
  );
  sl.registerFactory<OrdersCubit>(() => OrdersCubit(sl()));
  sl.registerFactory<OrderDetailsCubit>(() => OrderDetailsCubit(sl()));
  sl.registerFactory<ReportsCubit>(() => ReportsCubit(sl()));
  sl.registerLazySingleton<ScanRepo>(() => ScanRepoImpl(sl(), language));
  sl.registerFactory<ScanCubit>(() => ScanCubit(sl()));
  sl.registerFactory<TabCubit>(() => TabCubit());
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
