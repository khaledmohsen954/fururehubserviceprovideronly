import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../layout/global/auth/data/repo/auth_repo.dart';
import '../../layout/global/auth/presentation/cubit/auth_cubit.dart';
import '../../layout/global/auth/presentation/view/login_screen.dart';
import '../../layout/global/auth/presentation/view/splash_screen.dart';
import '../../layout/global/settings/presentation/cubit/language_cubit.dart';
import '../../layout/global/settings/presentation/view/language_screen.dart';
import '../../layout/global/welcome/presentation/view/welcome_screen.dart';
import '../../layout/service_provider/orders/data/model/order_model.dart';
import '../../layout/service_provider/orders/execution/scan/data/model/scan_result.dart';
import '../../layout/service_provider/orders/execution/scan/presentation/cubit/scan_cubit.dart';
import '../../layout/service_provider/orders/execution/scan/presentation/scan_screen.dart';
import '../../layout/service_provider/orders/execution/scan/presentation/vehicle_screen.dart';
import '../../layout/service_provider/orders/presentation/cubit/order_details_cubit.dart';
import '../../layout/service_provider/orders/presentation/view/order_details_screen.dart';
import '../../layout/service_provider/service_provider_bottom_nav/presentation/cubit/tab_cubit.dart';
import '../../layout/service_provider/service_provider_bottom_nav/presentation/view/provider_shell.dart';
import '../locale/app_locale_key.dart';
import '../services/services_locator.dart';
import 'routes_name.dart';

abstract final class AppRouters {
  static Route<void> onGenerateRoute(RouteSettings settings) =>
      MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => switch (settings.name) {
          RoutesName.splash => BlocProvider(
            create: (_) =>
                sl<AuthCubit>()..restore(onReady: SplashScreen.ready),
            child: const SplashScreen(),
          ),
          RoutesName.login => BlocProvider(
            create: (_) => sl<AuthCubit>(),
            child: const LoginScreen(),
          ),
          RoutesName.account => BlocProvider(
            create: (_) => sl<AuthCubit>(),
            child: switch (sl<AuthRepo>().current) {
              final p? => BlocProvider(
                create: (_) => sl<TabCubit>(),
                child: ProviderShell(profile: p),
              ),
              null => const LoginScreen(),
            },
          ),
          RoutesName.scan when sl<AuthRepo>().current != null => BlocProvider(
            create: (_) => sl<ScanCubit>(),
            child: const ScanScreen(),
          ),
          RoutesName.vehicle
              when settings.arguments is ScanResult &&
                  sl<AuthRepo>().current != null =>
            VehicleScreen(settings.arguments! as ScanResult),
          RoutesName.orderDetails
              when settings.arguments is OrderModel &&
                  sl<AuthRepo>().current != null =>
            BlocProvider(
              create: (_) =>
                  sl<OrderDetailsCubit>()
                    ..load(settings.arguments! as OrderModel),
              child: OrderDetailsScreen(settings.arguments! as OrderModel),
            ),
          RoutesName.welcome => const WelcomeScreen(),
          RoutesName.language => BlocProvider(
            create: (_) => sl<LanguageCubit>(),
            child: const LanguageScreen(),
          ),
          _ => Scaffold(body: Center(child: Text(AppLocaleKey.notFound.tr()))),
        },
      );
}
