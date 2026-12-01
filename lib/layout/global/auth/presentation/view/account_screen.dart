import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:futurehube/core/routes/routes_name.dart';
import 'package:futurehube/core/theme/app_color.dart';
import 'package:futurehube/core/theme/app_text_style.dart';
import 'package:futurehube/core/utils/app_images.dart';
import 'package:futurehube/core/utils/feedback_methods.dart';
import 'package:futurehube/core/utils/navigator_methods.dart';
import 'package:futurehube/layout/global/settings/presentation/view/widget/menu_group.dart';
import 'package:futurehube/layout/global/settings/presentation/view/widget/profile_avatar.dart';
import 'package:futurehube/layout/service_provider/service_provider_bottom_nav/presentation/cubit/tab_cubit.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/model/auth_model.dart';
import '../cubit/auth_cubit.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key, required this.profile});
  final ProviderProfile profile;
  void open(String route) => NavigatorMethods.pushNamed(route);
  Future<void> signOut(BuildContext c) async {
    final ok = await showModalBottomSheet<bool>(
      context: c,
      showDragHandle: true,
      builder: (d) => SafeArea(
        child: Padding(
          padding: EdgeInsets.all(24.r),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                AppLocaleKey.confirmSignOut.tr(),
                style: AppTextStyle.textD16B(d),
              ),
              Gap(18.h),
              FilledButton(
                onPressed: () => NavigatorMethods.back(true),
                child: Text(AppLocaleKey.signOut.tr()),
              ),
              OutlinedButton(
                onPressed: () => NavigatorMethods.back(false),
                child: Text(AppLocaleKey.cancel.tr()),
              ),
            ],
          ),
        ),
      ),
    );
    if (ok == true && c.mounted) {
      await c.read<AuthCubit>().logout(
        () => NavigatorMethods.pushNamedAndRemoveUntil(RoutesName.login),
      );
    }
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    body: SafeArea(
      child: BlocConsumer<AuthCubit, AuthState>(
        listener: (c, s) {
          if (s.exiting.error case final f?) {
            FeedbackMethods.errorDialog(
              c,
              f.serverText ? f.errMessage : f.errMessage.tr(),
            );
          }
        },
        builder: (c, s) => ListView(
          children: [
            SizedBox(
              height: 160.h,
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: 110.h,
                    child: ColoredBox(
                      color: AppColor.mainColor(c),
                      child: Align(
                        alignment: AlignmentDirectional.topEnd,
                        child: SvgPicture.asset(
                          AppImages.decoration,
                          width: 210.w,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  ProfileAvatar(
                    url: profile.photo,
                    onEdit: () => open(RoutesName.personal),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () => open(RoutesName.personal),
              child: Text(
                profile.name ?? AppLocaleKey.accountDetails.tr(),
                style: AppTextStyle.textD16B(c),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  MenuGroup(AppLocaleKey.profile, [
                    (
                      AppLocaleKey.reports,
                      AppImages.reportsitem,
                      () => c.read<TabCubit>().select(2),
                    ),
                    (
                      AppLocaleKey.orders,
                      AppImages.ordersitem,
                      () => c.read<TabCubit>().select(1),
                    ),
                    (
                      AppLocaleKey.language,
                      AppImages.languages,
                      () => open(RoutesName.language),
                    ),
                    (
                      AppLocaleKey.points,
                      AppImages.rewardStar,
                      () => open(RoutesName.rewards),
                    ),
                  ]),
                  Gap(20.h),
                  MenuGroup(AppLocaleKey.help, [
                    (
                      AppLocaleKey.termsOfUse,
                      AppImages.terms,
                      () => open(RoutesName.terms),
                    ),
                    (
                      AppLocaleKey.privacyPolicy,
                      AppImages.privacy,
                      () => open(RoutesName.privacy),
                    ),
                    (
                      AppLocaleKey.support,
                      AppImages.contact,
                      () => open(RoutesName.support),
                    ),
                    (
                      AppLocaleKey.aboutApp,
                      AppImages.mark,
                      () => open(RoutesName.about),
                    ),
                  ]),
                  Gap(8.h),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton(
                      onPressed: () => open(RoutesName.removeAccount),
                      child: Text(
                        AppLocaleKey.deleteAccount.tr(),
                        style: TextStyle(color: AppColor.error(c)),
                      ),
                    ),
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton(
                      onPressed: s.exiting.isLoading ? null : () => signOut(c),
                      child: Text(
                        AppLocaleKey.signOut.tr(),
                        style: TextStyle(color: AppColor.error(c)),
                      ),
                    ),
                  ),
                  Text(
                    AppLocaleKey.version.tr(args: ['1.0.0']),
                    textAlign: TextAlign.center,
                    style: AppTextStyle.textG14R(c),
                  ),
                  Gap(8.h),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
