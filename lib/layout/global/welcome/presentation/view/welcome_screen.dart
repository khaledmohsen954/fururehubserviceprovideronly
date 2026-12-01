import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:futurehube/core/custom_widgets/custom_button.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:futurehube/core/routes/routes_name.dart';
import 'package:futurehube/core/utils/navigator_methods.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import 'widget/welcome_caption.dart';
import 'widget/welcome_hero.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext c) => Scaffold(
    body: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Expanded(flex: 3, child: WelcomeHero()),
          Flexible(
            flex: 2,
            child: Padding(
              padding: EdgeInsetsDirectional.all(24.r),
              child: const Align(
                alignment: AlignmentDirectional.centerStart,
                child: WelcomeCaption(),
              ),
            ),
          ),
          Gap(12.h),
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(24.w, 0, 24.w, 20.h),
            child: CustomButton(
              label: AppLocaleKey.signIn.tr(),
              onPressed: () => NavigatorMethods.pushNamed(RoutesName.login),
            ),
          ),
          TextButton(
            onPressed: () => NavigatorMethods.pushNamed(RoutesName.language),
            child: Text(AppLocaleKey.language.tr()),
          ),
        ],
      ),
    ),
  );
}
