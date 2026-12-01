import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:futurehube/core/custom_widgets/custom_button.dart';
import 'package:futurehube/core/custom_widgets/custom_form_field.dart';
import 'package:futurehube/core/custom_widgets/design_preview_note.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:futurehube/core/theme/app_color.dart';
import 'package:futurehube/core/theme/app_text_style.dart';
import 'package:futurehube/core/utils/app_images.dart';
import 'package:futurehube/core/utils/feedback_methods.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import 'widget/member_page.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});
  @override
  Widget build(BuildContext c) => MemberPage(
    titleKey: AppLocaleKey.support,
    body: ListView(
      padding: EdgeInsets.all(24.r),
      children: [
        Image.asset(AppImages.support, height: 174.h, fit: BoxFit.contain),
        Gap(18.h),
        ContactGroup(AppLocaleKey.contactUs, [
          (AppImages.whatsapp, 'WhatsApp', '@Futurehub'),
          (AppImages.email, AppLocaleKey.email.tr(), 'Support@Futurehub.sa'),
        ]),
        Gap(18.h),
        ContactGroup(AppLocaleKey.socialMedia, [
          (AppImages.instagram, 'Instagram', '@Futurehub'),
          (AppImages.facebook, 'Facebook', '@Futurehub'),
          (AppImages.socialx, 'X', '@Futurehub'),
          (AppImages.youtube, 'YouTube', '@Futurehub'),
        ]),
        Gap(14.h),
        const SupportDraft(),
      ],
    ),
  );
}

class ContactGroup extends StatelessWidget {
  const ContactGroup(this.titleKey, this.items, {super.key});
  final String titleKey;
  final List<(String, String, String)> items;
  @override
  Widget build(BuildContext c) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(titleKey.tr(), style: AppTextStyle.textG14R(c)),
      Gap(8.h),
      Material(
        color: AppColor.card(c),
        borderRadius: BorderRadius.circular(14.r),
        child: Column(
          children: [
            for (final (asset, label, handle) in items)
              ListTile(
                leading: asset.endsWith('.svg')
                    ? SvgPicture.asset(asset, width: 24.r, height: 24.r)
                    : Image.asset(asset, width: 24.r, height: 24.r),
                title: Text(label, style: AppTextStyle.textG14R(c)),
                subtitle: Text(handle, style: AppTextStyle.textD16B(c)),
                onTap: () async {
                  await Clipboard.setData(ClipboardData(text: handle));
                  if (c.mounted) {
                    FeedbackMethods.toast(AppLocaleKey.supportCopied.tr());
                  }
                },
              ),
          ],
        ),
      ),
    ],
  );
}

class SupportDraft extends StatefulWidget {
  const SupportDraft({super.key});
  @override
  State<SupportDraft> createState() => _DraftState();
}

class _DraftState extends State<SupportDraft> {
  final form = GlobalKey<FormState>();
  String? requiredField(String? v) =>
      v?.trim().isNotEmpty == true ? null : AppLocaleKey.fillField.tr();
  @override
  Widget build(BuildContext c) => ExpansionTile(
    title: Text(AppLocaleKey.supportForm.tr()),
    children: [
      Form(
        key: form,
        child: Column(
          children: [
            CustomFormField(
              label: AppLocaleKey.supportSubject.tr(),
              validator: requiredField,
            ),
            Gap(12.h),
            TextFormField(
              decoration: InputDecoration(
                labelText: AppLocaleKey.supportMessage.tr(),
              ),
              minLines: 3,
              maxLines: 6,
              validator: requiredField,
            ),
            Gap(12.h),
            const DesignPreviewNote(),
            CustomButton(
              label: AppLocaleKey.sendMessage.tr(),
              onPressed: () {
                if (form.currentState!.validate()) DesignPreviewNote.explain(c);
              },
            ),
          ],
        ),
      ),
    ],
  );
}
