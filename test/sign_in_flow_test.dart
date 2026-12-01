import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:futurehube/app.dart';
import 'package:futurehube/core/locale/app_locales.dart';
import 'package:futurehube/core/network/end_points.dart';
import 'package:futurehube/core/services/services_locator.dart';
import 'package:futurehube/core/services/session_storage.dart';
import 'package:futurehube/layout/global/auth/presentation/view/account_screen.dart';
import 'package:futurehube/layout/service_provider/orders/execution/fulfilment/data/repo/pump_journal.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_test.dart' show jsonBody;
import 'foundation_test.dart' show Adapter, MemorySession;
import 'order_execution_test.dart' show MemoryPumpJournal;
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
      await sl.unregister<PumpJournal>();
      sl.registerSingleton<PumpJournal>(MemoryPumpJournal());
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
          EndPoints.branches => jsonBody({
            'data': [
              {'id': 1, 'name': 'Riyadh station'},
            ],
          }, 200),
          EndPoints.fuelOrders => jsonBody({
            'data': {
              'data': [
                {
                  'id': 123,
                  'reference_number': 'FH-TEST',
                  'total_price': 50,
                  'quantity': 20,
                  'status': 0,
                },
              ],
              'current_page': 1,
              'last_page': 1,
            },
          }, 200),
          '${EndPoints.fuelOrders}/123' => jsonBody({
            'data': {
              'id': 123,
              'reference_number': 'FH-TEST',
              'total_price': 50,
              'quantity': 20,
              'status': 0,
            },
          }, 200),
          EndPoints.fuelDayReport => jsonBody({
            'data': [
              {'fuel_name': '91', 'total_quantity': 20, 'total_price': 50},
            ],
          }, 200),
          '${EndPoints.fuelOrders}/receive-order' => jsonBody({
            'success': true,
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
      await tester.tap(find.text('View all'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Order FH-TEST'));
      await tester.pumpAndSettle();
      expect(find.text('Order details'), findsOneWidget);
      final next = find.text('Continue order');
      await tester.scrollUntilVisible(
        next,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(next);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Receive order'));
      await tester.pumpAndSettle();
      expect(find.text('Photograph vehicle plate'), findsWidgets);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reports').last);
      await tester.pumpAndSettle();
      expect(find.text('91'), findsOneWidget);
      await tester.tap(find.text('More').last);
      await tester.pumpAndSettle();
      final menuList = find.descendant(
        of: find.byType(AccountScreen),
        matching: find.byType(ListView),
      );
      await tester.dragUntilVisible(
        find.text('Sign out').hitTestable(),
        menuList,
        const Offset(0, -180),
      );
      await tester.pumpAndSettle();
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
