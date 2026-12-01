import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:futurehube/core/custom_widgets/custom_button.dart';
import 'package:futurehube/core/custom_widgets/custom_form_field.dart';
import 'package:futurehube/core/custom_widgets/design_preview_note.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:futurehube/core/theme/app_color.dart';
import 'package:futurehube/core/utils/feedback_methods.dart';
import 'package:futurehube/core/utils/navigator_methods.dart';
import 'package:futurehube/core/utils/validators.dart';
import 'package:futurehube/layout/global/auth/data/model/auth_model.dart';
import 'package:futurehube/layout/global/auth/presentation/view/widget/password_pair.dart';
import 'package:gap/gap.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import 'widget/member_page.dart';
import 'widget/profile_avatar.dart';

class ProfileEditorScreen extends StatefulWidget {
  const ProfileEditorScreen(this.profile, {super.key});
  final ProviderProfile profile;
  @override
  State<ProfileEditorScreen> createState() => _ProfileState();
}

class _ProfileState extends State<ProfileEditorScreen> {
  late final name = TextEditingController(text: widget.profile.name),
      mobile = TextEditingController(text: widget.profile.phone);
  final arabic = TextEditingController(),
      english = TextEditingController(),
      old = TextEditingController(),
      password = TextEditingController(),
      repeat = TextEditingController();
  final form = GlobalKey<FormState>();
  bool passwordTab = false;
  String? path;
  @override
  void initState() {
    super.initState();
    final company = widget.profile.company;
    if (company != null) {
      (RegExp(r'[\u0600-\u06ff]').hasMatch(company) ? arabic : english).text =
          company;
    }
  }

  @override
  void dispose() {
    for (final t in [name, mobile, arabic, english, old, password, repeat]) {
      t.dispose();
    }
    super.dispose();
  }

  Future<void> choosePhoto() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: Text(AppLocaleKey.fromCamera.tr()),
              onTap: () => NavigatorMethods.back(ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_outlined),
              title: Text(AppLocaleKey.fromGallery.tr()),
              onTap: () => NavigatorMethods.back(ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;
    try {
      final file = await ImagePicker().pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        requestFullMetadata: false,
      );
      if (file != null && mounted) setState(() => path = file.path);
    } on PlatformException {
      if (mounted) FeedbackMethods.toast(AppLocaleKey.photoFailed.tr());
    }
  }

  @override
  Widget build(BuildContext c) => MemberPage(
    titleKey: AppLocaleKey.accountDetails,
    body: Form(
      key: form,
      child: ListView(
        padding: EdgeInsets.all(24.r),
        children: [
          Center(
            child: ProfileAvatar(
              url: widget.profile.photo,
              localPath: path,
              onEdit: choosePhoto,
            ),
          ),
          Gap(22.h),
          SegmentedButton<bool>(
            style: SegmentedButton.styleFrom(
              backgroundColor: AppColor.card(c),
              foregroundColor: AppColor.greyColor(c),
              selectedBackgroundColor: AppColor.mainColor(c),
              selectedForegroundColor: AppColor.light,
              side: BorderSide.none,
            ),
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: false,
                label: Text(AppLocaleKey.basicInfo.tr()),
              ),
              ButtonSegment(
                value: true,
                label: Text(AppLocaleKey.password.tr()),
              ),
            ],
            selected: {passwordTab},
            onSelectionChanged: (s) => setState(() => passwordTab = s.single),
          ),
          Gap(24.h),
          if (passwordTab) ...[
            CustomFormField(
              controller: old,
              label: AppLocaleKey.oldPassword.tr(),
              obscureText: true,
              validator: requiredField,
            ),
            Gap(12.h),
            PasswordPair(password, repeat),
          ] else ...[
            CustomFormField(
              label: AppLocaleKey.displayName.tr(),
              controller: name,
              validator: requiredField,
            ),
            Gap(12.h),
            CustomFormField(
              label: AppLocaleKey.mobile.tr(),
              controller: mobile,
              keyboardType: TextInputType.phone,
              validator: (s) => Validators.saudiMobile(s ?? '')
                  ? null
                  : AppLocaleKey.invalidMobile.tr(),
            ),
            Gap(12.h),
            CustomFormField(
              label: AppLocaleKey.companyAr.tr(),
              controller: arabic,
            ),
            Gap(12.h),
            CustomFormField(
              label: AppLocaleKey.companyEn.tr(),
              controller: english,
            ),
          ],
          Gap(22.h),
          const DesignPreviewNote(),
          Gap(12.h),
          CustomButton(
            label:
                (passwordTab
                        ? AppLocaleKey.changePassword
                        : AppLocaleKey.saveChanges)
                    .tr(),
            onPressed: () {
              if (form.currentState!.validate()) DesignPreviewNote.explain(c);
            },
          ),
        ],
      ),
    ),
  );
  String? requiredField(String? value) =>
      value?.trim().isNotEmpty == true ? null : AppLocaleKey.fillField.tr();
}
