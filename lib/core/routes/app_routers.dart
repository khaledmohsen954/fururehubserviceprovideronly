import 'package:material_ui/material_ui.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../layout/global/settings/presentation/view/language_screen.dart';
import '../../layout/global/settings/presentation/cubit/language_cubit.dart';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../services/services_locator.dart';
import '../../layout/global/welcome/presentation/view/welcome_screen.dart';
import '../locale/app_locale_key.dart';
import 'routes_name.dart';

abstract final class AppRouters {
  static Route<void> onGenerateRoute(RouteSettings settings) =>
      MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => switch (settings.name) {
          RoutesName.welcome => const WelcomeScreen(),
          RoutesName.language => BlocProvider(
            create: (_) => sl<LanguageCubit>(),
            child: const LanguageScreen(),
          ),
          _ => Scaffold(body: Center(child: Text(AppLocaleKey.notFound.tr()))),
        },
      );
}
