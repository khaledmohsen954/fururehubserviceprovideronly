import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import 'core/locale/app_locale_key.dart';
import 'core/routes/app_routers.dart';
import 'core/routes/routes_name.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/feedback_methods.dart';
import 'core/utils/navigator_methods.dart';

class FutureHubeApp extends StatelessWidget {
  const FutureHubeApp({super.key, this.initialRoute = RoutesName.splash});
  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    final locale = context.locale;
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (c, _) => MaterialApp(
        onGenerateTitle: (_) => AppLocaleKey.appName.tr(),
        debugShowCheckedModeBanner: false,
        navigatorKey: NavigatorMethods.key,
        scaffoldMessengerKey: FeedbackMethods.messenger,
        locale: locale,
        supportedLocales: context.supportedLocales,
        localizationsDelegates: [
          ...GlobalMaterialLocalizations.delegates,
          ...context.localizationDelegates,
        ],
        theme: AppTheme.light(locale),
        initialRoute: initialRoute,
        onGenerateInitialRoutes: (route) => [
          AppRouters.onGenerateRoute(RouteSettings(name: route)),
        ],
        onGenerateRoute: AppRouters.onGenerateRoute,
      ),
    );
  }
}
