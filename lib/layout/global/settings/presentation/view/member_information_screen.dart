import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:futurehube/core/custom_widgets/custom_button.dart';
import 'package:futurehube/core/custom_widgets/design_preview_note.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:futurehube/core/theme/app_color.dart';
import 'package:futurehube/core/theme/app_text_style.dart';
import 'package:futurehube/core/utils/app_images.dart';
import 'package:futurehube/core/utils/navigator_methods.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import 'widget/member_page.dart';

class MemberInformationScreen extends StatelessWidget {
  const MemberInformationScreen(this.titleKey, {super.key});
  final String titleKey;
  @override
  Widget build(BuildContext c) {
    final about = titleKey == AppLocaleKey.aboutApp;
    return MemberPage(
      titleKey: titleKey,
      body: ListView(
        padding: EdgeInsets.all(24.r),
        children: [
          if (about) ...[
            Center(
              child: Image.asset(AppImages.mark, width: 78.r, height: 78.r),
            ),
            Gap(16.h),
            Text(
              AppLocaleKey.appName.tr(),
              style: AppTextStyle.headline(c),
              textAlign: TextAlign.center,
            ),
            Gap(20.h),
            Text(AppLocaleKey.aboutBody.tr()),
            Gap(16.h),
            Text(
              AppLocaleKey.version.tr(args: ['1.0.0']),
              textAlign: TextAlign.center,
            ),
          ] else ...[
            Text(
              AppLocaleKey.legalPreview.tr(),
              style: AppTextStyle.textG14R(c),
            ),
            Gap(22.h),
            for (final (heading, body)
                in (titleKey == AppLocaleKey.privacyPolicy
                    ? [
                        (
                          AppLocaleKey.privacyData,
                          AppLocaleKey.privacyDataBody,
                        ),
                        (
                          AppLocaleKey.privacyPhoto,
                          AppLocaleKey.privacyPhotoBody,
                        ),
                      ]
                    : [
                        (
                          AppLocaleKey.termsAccess,
                          AppLocaleKey.termsAccessBody,
                        ),
                        (
                          AppLocaleKey.termsOrders,
                          AppLocaleKey.termsOrdersBody,
                        ),
                      ])) ...[
              Text(heading.tr(), style: AppTextStyle.textD16B(c)),
              Gap(8.h),
              Text(
                body.tr(),
                style: AppTextStyle.textG14R(c).copyWith(height: 1.8),
              ),
              Gap(18.h),
            ],
            const Divider(),
            Text(
              AppLocaleKey.policyPending.tr(),
              style: AppTextStyle.textG14R(c),
            ),
          ],
        ],
      ),
    );
  }
}

class DeleteAccountScreen extends StatelessWidget {
  const DeleteAccountScreen({super.key});
  @override
  Widget build(BuildContext c) => MemberPage(
    titleKey: AppLocaleKey.deleteAccount,
    body: ListView(
      padding: EdgeInsets.all(24.r),
      children: [
        Icon(
          Icons.person_remove_outlined,
          size: 64.r,
          color: AppColor.error(c),
        ),
        Gap(20.h),
        Text(
          AppLocaleKey.deleteConfirm.tr(),
          style: AppTextStyle.headline(c),
          textAlign: TextAlign.center,
        ),
        Gap(16.h),
        const DesignPreviewNote(),
        Gap(24.h),
        CustomButton(
          label: AppLocaleKey.deleteAccount.tr(),
          onPressed: () => showModalBottomSheet<void>(
            context: c,
            showDragHandle: true,
            builder: (d) => SafeArea(
              child: Padding(
                padding: EdgeInsets.all(24.r),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      AppLocaleKey.deleteConfirm.tr(),
                      style: AppTextStyle.textD16B(d),
                    ),
                    Gap(16.h),
                    Text(AppLocaleKey.localOnly.tr()),
                    Gap(16.h),
                    CustomButton(
                      label: AppLocaleKey.close.tr(),
                      onPressed: NavigatorMethods.back,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        TextButton(
          onPressed: NavigatorMethods.back,
          child: Text(AppLocaleKey.cancel.tr()),
        ),
      ],
    ),
  );
}
