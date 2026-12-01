import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import 'app.dart';
import 'core/locale/app_locales.dart';
import 'core/routes/routes_name.dart';
import 'core/services/services_locator.dart';
import 'core/utils/navigator_methods.dart';
import 'layout/global/auth/data/repo/auth_repo.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  configureDependencies(
    language: () {
      final c = NavigatorMethods.key.currentContext;
      return c == null ? AppLocales.arabic.languageCode : c.locale.languageCode;
    },
    onExpired: () {
      sl<AuthRepo>().forgetProfile();
      if (NavigatorMethods.key.currentState != null) {
        NavigatorMethods.pushNamedAndRemoveUntil(RoutesName.login);
      }
    },
  );
  runApp(
    EasyLocalization(
      path: AppLocales.directory,
      supportedLocales: AppLocales.supported,
      startLocale: AppLocales.arabic,
      fallbackLocale: AppLocales.arabic,
      child: const FutureHubeApp(),
    ),
  );
}
