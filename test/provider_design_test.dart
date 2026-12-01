import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:futurehube/app.dart';
import 'package:futurehube/core/locale/app_locales.dart';
import 'package:futurehube/core/routes/routes_name.dart';
import 'package:futurehube/core/services/services_locator.dart';
import 'package:futurehube/core/utils/navigator_methods.dart';
import 'package:futurehube/layout/global/auth/data/model/auth_model.dart';
import 'package:futurehube/layout/global/auth/data/repo/auth_repo.dart';
import 'package:futurehube/layout/global/settings/presentation/view/design_gallery.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'foundation_test.dart' show Adapter;
import 'welcome_test.dart' show TestTranslations;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });
  setUp(() {
    configureDependencies(language: () => 'ar', onExpired: () {});
    sl<Dio>().httpClientAdapter = Adapter(
      (request) => throw StateError(
        'Unexpected API call on preview page: ${request.path}',
      ),
    );
  });
  tearDown(() => sl.reset());

  Future<void> mount(
    WidgetTester tester,
    String route, {
    Locale? locale,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 740);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: AppLocales.supported,
        startLocale: locale ?? AppLocales.arabic,
        saveLocale: false,
        path: AppLocales.directory,
        assetLoader: const TestTranslations(),
        child: FutureHubeApp(initialRoute: route),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final route in [RoutesName.activate, RoutesName.recover]) {
    testWidgets(
      '$route validates phone, previews code and password without an API call',
      (tester) async {
        await mount(tester, route);
        await tester.tap(find.text('معاينة الخطوة التالية'));
        await tester.pump();
        expect(find.byType(EditableText), findsOneWidget);
        await tester.enterText(find.byType(EditableText), '٠٥٠٠٠٠٠٠٠٠');
        await tester.tap(find.text('معاينة الخطوة التالية'));
        await tester.pumpAndSettle();
        expect(find.byType(EditableText), findsNWidgets(6));
        for (var i = 0; i < 6; i++) {
          await tester.enterText(find.byType(EditableText).at(i), '١');
        }
        await tester.tap(find.text('معاينة الخطوة التالية'));
        await tester.pumpAndSettle();
        expect(find.byType(EditableText), findsNWidgets(2));
        expect(sl<AuthRepo>().current, isNull);
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets(
    'account editor and deletion confirmation preserve the signed-in profile',
    (tester) async {
      const profile = ProviderProfile(
        id: 'fixture',
        name: 'Operator',
        phone: '0500000000',
      );
      (sl<AuthRepo>() as AuthRepoImpl).current = profile;
      await mount(tester, RoutesName.personal, locale: AppLocales.english);
      expect(find.text('Operator'), findsOneWidget);
      await tester.tap(find.text('Password'));
      await tester.pumpAndSettle();
      expect(find.text('Current password'), findsOneWidget);
      NavigatorMethods.pushNamed(RoutesName.removeAccount);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete account').last);
      await tester.pumpAndSettle();
      expect(sl<AuthRepo>().current, same(profile));
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('preview access never grants access to station order routes', (
    tester,
  ) async {
    await mount(tester, RoutesName.welcome);
    NavigatorMethods.pushNamed(
      RoutesName.scan,
      arguments: const DesignRequest(),
    );
    await tester.pumpAndSettle();
    expect(find.text('notFound'.tr()), findsOneWidget);
    expect(sl<AuthRepo>().current, isNull);
  });
  if (DesignGallery.enabled) {
    testWidgets(
      'review build links each design screen without a station account',
      (tester) async {
        await mount(tester, RoutesName.gallery, locale: AppLocales.english);
        for (final title in [
          'Account details',
          'Notifications',
          'My points',
          'Support',
          'Privacy policy',
          'Terms and conditions',
          'About the app',
          'Delete account',
          'Car wash',
          'Vehicle maintenance',
          'Short order',
          'Completion screen',
          'Failure screen',
        ]) {
          final link = find.text(title);
          await tester.scrollUntilVisible(
            link,
            180,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.tap(link);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 500));
          expect(tester.takeException(), isNull, reason: title);
          NavigatorMethods.back();
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 500));
        }
        expect(sl<AuthRepo>().current, isNull);
      },
    );
  }
}
