import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:futurehube/core/custom_widgets/custom_button.dart';
import 'package:futurehube/core/custom_widgets/custom_form_field.dart';
import 'package:futurehube/core/custom_widgets/design_preview_note.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:futurehube/core/theme/app_color.dart';
import 'package:futurehube/core/theme/app_text_style.dart';
import 'package:futurehube/core/utils/app_images.dart';
import 'package:futurehube/core/utils/navigator_methods.dart';
import 'package:futurehube/core/utils/validators.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import 'widget/access_code_boxes.dart';
import 'widget/password_pair.dart';

enum AccessStage { phone, code, password }

class AccessPreviewScreen extends StatefulWidget {
  const AccessPreviewScreen({
    super.key,
    required this.activation,
    this.initialNumber,
  });
  final bool activation;
  final String? initialNumber;
  @override
  State<AccessPreviewScreen> createState() => _AccessPreviewState();
}

class _AccessPreviewState extends State<AccessPreviewScreen> {
  final form = GlobalKey<FormState>();
  late final phone = TextEditingController(text: widget.initialNumber);
  final code = TextEditingController(),
      password = TextEditingController(),
      confirmation = TextEditingController();
  AccessStage stage = AccessStage.phone;
  @override
  void dispose() {
    for (final t in [phone, code, password, confirmation]) {
      t.dispose();
    }
    super.dispose();
  }

  void back() {
    if (stage == AccessStage.phone) {
      NavigatorMethods.back();
      return;
    }
    setState(() {
      stage = AccessStage.values[stage.index - 1];
      code.clear();
      password.clear();
      confirmation.clear();
    });
  }

  void next() {
    if (!form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    if (stage == AccessStage.password) {
      NavigatorMethods.back();
      return;
    }
    setState(() => stage = AccessStage.values[stage.index + 1]);
  }

  @override
  Widget build(BuildContext c) {
    final title =
        (widget.activation
                ? AppLocaleKey.activateAccount
                : AppLocaleKey.recover)
            .tr();
    return PopScope(
      canPop: stage == AccessStage.phone,
      onPopInvokedWithResult: (p, _) {
        if (!p) back();
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Container(
                height: 157.h.clamp(110, 190),
                width: double.infinity,
                decoration: BoxDecoration(color: AppColor.mainColor(c)),
                child: Stack(
                  children: [
                    PositionedDirectional(
                      end: 0,
                      top: 0,
                      bottom: 0,
                      child: SvgPicture.asset(
                        AppImages.decoration,
                        width: 210.w,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Align(
                      alignment: AlignmentDirectional.topStart,
                      child: IconButton(
                        onPressed: back,
                        icon: BackButtonIcon(),
                        color: AppColor.light,
                        tooltip: AppLocaleKey.back.tr(),
                      ),
                    ),
                    PositionedDirectional(
                      start: 24.w,
                      end: 24.w,
                      bottom: 18.h,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Image.asset(
                            AppImages.wordmark,
                            width: 92.w,
                            height: 32.h,
                            fit: BoxFit.cover,
                          ),
                          Gap(6.h),
                          Text(title, style: AppTextStyle.inverseHeading(c)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Form(
                  key: form,
                  child: ListView(
                    key: ValueKey(stage),
                    padding: EdgeInsets.fromLTRB(24.w, 22.h, 24.w, 12.h),
                    children: [
                      Text(
                        (switch (stage) {
                          AccessStage.phone =>
                            widget.activation
                                ? AppLocaleKey.activationWelcome
                                : AppLocaleKey.recoveryIntro,
                          AccessStage.code => AppLocaleKey.otpPreview,
                          AccessStage.password => AppLocaleKey.passwordIntro,
                        }).tr(),
                        textAlign: TextAlign.center,
                        style: AppTextStyle.textD16B(c),
                      ),
                      Gap(20.h),
                      if (stage == AccessStage.phone)
                        CustomFormField(
                          label: AppLocaleKey.mobile.tr(),
                          controller: phone,
                          keyboardType: TextInputType.phone,
                          validator: (v) => Validators.saudiMobile(v ?? '')
                              ? null
                              : AppLocaleKey.invalidMobile.tr(),
                        ),
                      if (stage == AccessStage.code) ...[
                        TextButton(
                          onPressed: back,
                          child: Text(
                            '${phone.text} · ${AppLocaleKey.changeMobile.tr()}',
                          ),
                        ),
                        AccessCodeBoxes(code),
                        TextButton(
                          onPressed: () => DesignPreviewNote.explain(c),
                          child: Text(AppLocaleKey.resend.tr()),
                        ),
                      ],
                      if (stage == AccessStage.password) ...[
                        if (widget.activation)
                          Text(phone.text, textAlign: TextAlign.center),
                        PasswordPair(password, confirmation),
                      ],
                      Gap(20.h),
                      const DesignPreviewNote(),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(24.w, 8.h, 24.w, 18.h),
                child: CustomButton(
                  label:
                      (stage == AccessStage.password
                              ? AppLocaleKey.previewEnd
                              : AppLocaleKey.previewNext)
                          .tr(),
                  onPressed: next,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
