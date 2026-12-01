import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:futurehube/core/custom_widgets/custom_button.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:futurehube/core/routes/routes_name.dart';
import 'package:futurehube/core/theme/app_color.dart';
import 'package:futurehube/core/theme/app_text_style.dart';
import 'package:futurehube/core/utils/app_images.dart';
import 'package:futurehube/core/utils/navigator_methods.dart';
import 'package:futurehube/layout/global/settings/presentation/view/design_gallery.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import 'widget/welcome_caption.dart';
import 'widget/welcome_hero.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});
  @override
  State<WelcomeScreen> createState() => _WelcomeState();
}

class _WelcomeState extends State<WelcomeScreen> {
  final pages = PageController();
  int index = 0;
  @override
  void dispose() {
    pages.dispose();
    super.dispose();
  }

  void login() => NavigatorMethods.pushNamed(RoutesName.login);
  @override
  Widget build(BuildContext c) => Scaffold(
    body: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: PageView(
              controller: pages,
              onPageChanged: (i) => setState(() => index = i),
              children: [
                for (var i = 0; i < 3; i++)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: 3,
                        child: i == 0
                            ? const WelcomeHero()
                            : Stack(
                                fit: StackFit.expand,
                                children: [
                                  ColoredBox(color: AppColor.card(c)),
                                  Align(
                                    alignment: Alignment.bottomCenter,
                                    child: Image.asset(
                                      i == 1
                                          ? AppImages.intro2
                                          : AppImages.intro3,
                                      fit: BoxFit.cover,
                                      width: double.infinity,
                                      height: double.infinity,
                                    ),
                                  ),
                                  PositionedDirectional(
                                    top: 16.r,
                                    start: 20.r,
                                    child: Image.asset(
                                      AppImages.mark,
                                      width: 36.r,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                      Flexible(
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 24.w,
                            vertical: 10.h,
                          ),
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: i == 0
                                ? const WelcomeCaption()
                                : Text(
                                    (i == 1
                                            ? AppLocaleKey.intro2
                                            : AppLocaleKey.intro3)
                                        .tr(),
                                    style: AppTextStyle.headline(c),
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < 3; i++)
                Container(
                  margin: EdgeInsets.symmetric(horizontal: 2.w),
                  width: (i == index ? 36 : 8).w,
                  height: 7.h,
                  decoration: BoxDecoration(
                    color: i == index
                        ? AppColor.brand
                        : AppColor.muted.withValues(alpha: .3),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
            ],
          ),
          Gap(10.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: CustomButton(
              label: (index == 2 ? AppLocaleKey.signIn : AppLocaleKey.next)
                  .tr(),
              onPressed: index == 2
                  ? login
                  : () => pages.nextPage(
                      duration: const Duration(milliseconds: 240),
                      curve: Curves.easeOut,
                    ),
            ),
          ),
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              if (index < 2)
                TextButton(
                  onPressed: login,
                  child: Text(AppLocaleKey.signIn.tr()),
                ),
              if (index > 0)
                TextButton(
                  onPressed: () => pages.previousPage(
                    duration: const Duration(milliseconds: 240),
                    curve: Curves.easeOut,
                  ),
                  child: Text(AppLocaleKey.back.tr()),
                ),
              TextButton(
                onPressed: () =>
                    NavigatorMethods.pushNamed(RoutesName.language),
                child: Text(AppLocaleKey.language.tr()),
              ),
              if (DesignGallery.enabled)
                TextButton(
                  onPressed: () =>
                      NavigatorMethods.pushNamed(RoutesName.gallery),
                  child: Text(AppLocaleKey.designReview.tr()),
                ),
            ],
          ),
        ],
      ),
    ),
  );
}
