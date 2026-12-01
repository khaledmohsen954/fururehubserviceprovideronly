import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:futurehube/app.dart';
import 'package:futurehube/core/locale/app_locales.dart';
import 'package:futurehube/core/routes/routes_name.dart';
import 'package:futurehube/core/services/services_locator.dart';
import 'package:futurehube/layout/global/welcome/presentation/view/welcome_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TestTranslations extends AssetLoader {
  const TestTranslations();
  @override
  Future<Map<String, dynamic>> load(String path, Locale locale) async =>
      jsonDecode(File('$path/${locale.languageCode}.json').readAsStringSync())
          as Map<String, dynamic>;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    configureDependencies(language: () => 'ar', onExpired: () {});
  });
  tearDownAll(() => sl.reset());
  for (final locale in AppLocales.supported) {
    for (final size in [
      const Size(360, 640),
      const Size(430, 932),
      const Size(800, 1200),
    ]) {
      testWidgets('welcome and language navigation at $size in $locale', (
        tester,
      ) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          EasyLocalization(
            supportedLocales: AppLocales.supported,
            startLocale: locale,
            fallbackLocale: AppLocales.arabic,
            saveLocale: false,
            path: AppLocales.directory,
            assetLoader: const TestTranslations(),
            child: const FutureHubeApp(initialRoute: RoutesName.welcome),
          ),
        );
        await tester.pumpAndSettle();
        final welcome = find.byType(WelcomeScreen);
        expect(welcome, findsOneWidget);
        expect(
          Directionality.of(tester.element(welcome)),
          locale == AppLocales.english
              ? ui.TextDirection.ltr
              : ui.TextDirection.rtl,
        );
        await tester.tap(find.text('language'.tr()));
        await tester.pumpAndSettle();
        final next = locale == AppLocales.english
            ? AppLocales.arabic
            : AppLocales.english;
        await tester.tap(find.text(AppLocales.names[next]!.tr()));
        await tester.pumpAndSettle();
        expect(welcome, findsOneWidget);
        expect(tester.element(welcome).locale, next);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
