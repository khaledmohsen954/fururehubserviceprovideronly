import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:futurehube/core/custom_widgets/custom_form_field.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

class PasswordPair extends StatelessWidget {
  const PasswordPair(this.password, this.confirmation, {super.key});
  final TextEditingController password, confirmation;
  @override
  Widget build(BuildContext c) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      CustomFormField(
        label: AppLocaleKey.newPassword.tr(),
        controller: password,
        obscureText: true,
        validator: (v) =>
            (v?.length ?? 0) >= 8 ? null : AppLocaleKey.passwordRule.tr(),
      ),
      Gap(14.h),
      CustomFormField(
        label: AppLocaleKey.repeatPassword.tr(),
        controller: confirmation,
        obscureText: true,
        validator: (v) => v != null && v.isNotEmpty && v == password.text
            ? null
            : AppLocaleKey.passwordMismatch.tr(),
      ),
      Gap(8.h),
      Text(AppLocaleKey.passwordRule.tr()),
    ],
  );
}
