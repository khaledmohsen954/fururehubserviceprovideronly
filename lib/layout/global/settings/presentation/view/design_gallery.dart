import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:futurehube/core/custom_widgets/custom_app_bar.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:futurehube/core/routes/routes_name.dart';
import 'package:futurehube/core/theme/app_text_style.dart';
import 'package:futurehube/core/utils/navigator_methods.dart';
import 'package:material_ui/material_ui.dart';

class DesignRequest {
  const DesignRequest();
}

class DesignGallery extends StatelessWidget {
  const DesignGallery({super.key});
  // The review build can open presentation-only pages. Transaction routes retain their session guard.
  static const enabled =
      kDebugMode && bool.fromEnvironment('FUTUREHUB_UI_PREVIEW');
  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: CustomAppBar(c, titleText: AppLocaleKey.designReview.tr()),
    body: SafeArea(
      child: ListView(
        padding: EdgeInsets.all(20.r),
        children: [
          for (final (route, label) in [
            (RoutesName.activate, AppLocaleKey.activateAccount),
            (RoutesName.recover, AppLocaleKey.recover),
            (RoutesName.personal, AppLocaleKey.accountDetails),
            (RoutesName.alerts, AppLocaleKey.notifications),
            (RoutesName.rewards, AppLocaleKey.points),
            (RoutesName.support, AppLocaleKey.support),
            (RoutesName.privacy, AppLocaleKey.privacyPolicy),
            (RoutesName.terms, AppLocaleKey.termsOfUse),
            (RoutesName.about, AppLocaleKey.aboutApp),
            (RoutesName.removeAccount, AppLocaleKey.deleteAccount),
            (RoutesName.washPreview, AppLocaleKey.carWash),
            (RoutesName.repairPreview, AppLocaleKey.repair),
            (RoutesName.shortPreview, AppLocaleKey.shortJourney),
            (RoutesName.successPreview, AppLocaleKey.viewSuccess),
            (RoutesName.failurePreview, AppLocaleKey.viewFailure),
          ])
            ListTile(
              title: Text(label.tr(), style: AppTextStyle.textD16B(c)),
              trailing: const Icon(Icons.navigate_next),
              onTap: () => NavigatorMethods.pushNamed(
                route,
                arguments: const DesignRequest(),
              ),
            ),
        ],
      ),
    ),
  );
}
