import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../layout/global/auth/data/model/auth_model.dart';
import '../../layout/global/auth/data/repo/auth_repo.dart';
import '../../layout/global/auth/presentation/cubit/auth_cubit.dart';
import '../../layout/global/auth/presentation/view/access_preview_screen.dart';
import '../../layout/global/auth/presentation/view/login_screen.dart';
import '../../layout/global/auth/presentation/view/splash_screen.dart';
import '../../layout/global/settings/presentation/cubit/language_cubit.dart';
import '../../layout/global/settings/presentation/view/activity_screen.dart';
import '../../layout/global/settings/presentation/view/design_gallery.dart';
import '../../layout/global/settings/presentation/view/help_screen.dart';
import '../../layout/global/settings/presentation/view/language_screen.dart';
import '../../layout/global/settings/presentation/view/member_information_screen.dart';
import '../../layout/global/settings/presentation/view/profile_editor_screen.dart';
import '../../layout/global/welcome/presentation/view/welcome_screen.dart';
import '../../layout/service_provider/orders/data/model/order_model.dart';
import '../../layout/service_provider/orders/execution/fulfilment/presentation/cubit/create_fuel_cubit.dart';
import '../../layout/service_provider/orders/execution/fulfilment/presentation/cubit/fulfilment_cubit.dart';
import '../../layout/service_provider/orders/execution/fulfilment/presentation/fulfilment_screen.dart';
import '../../layout/service_provider/orders/execution/fulfilment/presentation/widget/order_outcome_screen.dart';
import '../../layout/service_provider/orders/execution/fulfilment/presentation/widget/service_journey_preview.dart';
import '../../layout/service_provider/orders/execution/fulfilment/presentation/widget/short_order_preview.dart';
import '../../layout/service_provider/orders/execution/scan/data/model/scan_result.dart';
import '../../layout/service_provider/orders/execution/scan/presentation/cubit/scan_cubit.dart';
import '../../layout/service_provider/orders/execution/scan/presentation/scan_screen.dart';
import '../../layout/service_provider/orders/execution/scan/presentation/vehicle_screen.dart';
import '../../layout/service_provider/orders/presentation/cubit/order_details_cubit.dart';
import '../../layout/service_provider/orders/presentation/view/order_details_screen.dart';
import '../../layout/service_provider/service_provider_bottom_nav/presentation/cubit/tab_cubit.dart';
import '../../layout/service_provider/service_provider_bottom_nav/presentation/view/provider_shell.dart';
import '../custom_widgets/capture_screen.dart';
import '../locale/app_locale_key.dart';
import '../services/photo_evidence.dart';
import '../services/services_locator.dart';
import '../utils/navigator_methods.dart';
import 'routes_name.dart';

abstract final class AppRouters {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    if (settings.name == RoutesName.capture &&
        settings.arguments is String &&
        sl<AuthRepo>().current != null) {
      return MaterialPageRoute<CapturedPhoto>(
        settings: settings,
        builder: (_) => CaptureScreen(settings.arguments! as String),
      );
    }
    final preview =
        DesignGallery.enabled && settings.arguments is DesignRequest;
    final member = sl<AuthRepo>().current;
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => switch (settings.name) {
        RoutesName.washPreview || RoutesName.repairPreview when preview =>
          ServiceJourneyPreview(wash: settings.name == RoutesName.washPreview),
        RoutesName.shortPreview when preview => const ShortOrderPreview(),
        RoutesName.successPreview ||
        RoutesName.failurePreview when preview => OrderOutcomeScreen(
          success: settings.name == RoutesName.successPreview,
          preview: true,
          onDone: NavigatorMethods.back,
        ),
        RoutesName.gallery when DesignGallery.enabled => const DesignGallery(),
        RoutesName.activate || RoutesName.recover => AccessPreviewScreen(
          activation: settings.name == RoutesName.activate,
          initialNumber: settings.arguments is String
              ? settings.arguments as String
              : null,
        ),
        RoutesName.personal when member != null || preview =>
          ProfileEditorScreen(member ?? const ProviderProfile()),
        RoutesName.alerts || RoutesName.rewards
            when member != null || preview =>
          ActivityScreen(points: settings.name == RoutesName.rewards),
        RoutesName.support when member != null || preview => const HelpScreen(),
        RoutesName.removeAccount when member != null || preview =>
          const DeleteAccountScreen(),
        RoutesName.about || RoutesName.terms || RoutesName.privacy
            when member != null || preview =>
          MemberInformationScreen(switch (settings.name) {
            RoutesName.about => AppLocaleKey.aboutApp,
            RoutesName.terms => AppLocaleKey.termsOfUse,
            _ => AppLocaleKey.privacyPolicy,
          }),
        RoutesName.splash => BlocProvider(
          create: (_) => sl<AuthCubit>()..restore(onReady: SplashScreen.ready),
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
              child: ProviderShell(key: ProviderShell.shellKey, profile: p),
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
          BlocProvider(
            create: (_) => sl<CreateFuelCubit>(),
            child: VehicleScreen(settings.arguments! as ScanResult),
          ),
        RoutesName.fulfil
            when settings.arguments is OrderModel &&
                sl<AuthRepo>().current != null =>
          BlocProvider(
            create: (_) =>
                sl<FulfilmentCubit>(param1: settings.arguments! as OrderModel)
                  ..initialize(),
            child: FulfilmentScreen(settings.arguments! as OrderModel),
          ),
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
}
