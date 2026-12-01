import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:futurehube/app.dart';
import 'package:futurehube/core/locale/app_locales.dart';
import 'package:futurehube/core/network/end_points.dart';
import 'package:futurehube/core/services/services_locator.dart';
import 'package:futurehube/core/services/session_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_test.dart' show jsonBody;
import 'foundation_test.dart' show Adapter, MemorySession;
import 'welcome_test.dart' show TestTranslations;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });
  testWidgets(
    'attendant signs in through the normal entry point and signs out',
    (tester) async {
      final storage = MemorySession()..token = null;
      configureDependencies(language: () => 'en', onExpired: () {});
      await sl.unregister<SessionStorage>();
      sl.registerSingleton<SessionStorage>(storage);
      sl<Dio>().httpClientAdapter = Adapter(
        (r) => switch (r.path) {
          EndPoints.login => jsonBody({
            'data': {'token': 'widget-test-token'},
          }, 200),
          EndPoints.profile => jsonBody({
            'data': {'id': 1, 'name': 'Test attendant', 'mobile': '0500000000'},
          }, 200),
          EndPoints.logout => jsonBody({}, 200),
          _ => throw StateError(r.path),
        },
      );
      addTearDown(() => sl.reset());
      await tester.pumpWidget(
        EasyLocalization(
          supportedLocales: AppLocales.supported,
          startLocale: AppLocales.english,
          saveLocale: false,
          path: AppLocales.directory,
          assetLoader: const TestTranslations(),
          child: const FutureHubeApp(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText), '0500000000');
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText), 'unit-test-only');
      await tester.tap(find.text('Sign in').last);
      await tester.pumpAndSettle();
      expect(find.text('Test attendant'), findsOneWidget);
      expect(storage.token, 'widget-test-token');
      await tester.tap(find.text('Sign out'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign out').last);
      await tester.pumpAndSettle();
      expect(storage.token, isNull);
      expect(find.text('Next'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
