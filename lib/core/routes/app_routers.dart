import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../layout/global/auth/data/repo/auth_repo.dart';
import '../../layout/global/auth/presentation/cubit/auth_cubit.dart';
import '../../layout/global/auth/presentation/view/account_screen.dart';
import '../../layout/global/auth/presentation/view/login_screen.dart';
import '../../layout/global/auth/presentation/view/splash_screen.dart';
import '../../layout/global/settings/presentation/cubit/language_cubit.dart';
import '../../layout/global/settings/presentation/view/language_screen.dart';
import '../../layout/global/welcome/presentation/view/welcome_screen.dart';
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
              final p? => AccountScreen(profile: p),
              null => const LoginScreen(),
            },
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
