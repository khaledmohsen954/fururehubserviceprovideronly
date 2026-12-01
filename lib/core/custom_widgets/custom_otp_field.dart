import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../locale/app_locale_key.dart';
import '../utils/validators.dart';
import 'custom_form_field.dart';

class CustomOtpField extends StatelessWidget {
  const CustomOtpField({super.key, required this.controller, this.onChanged});
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext c) => CustomFormField(
    label: AppLocaleKey.otp.tr(),
    controller: controller,
    keyboardType: TextInputType.number,
    maxLength: 6,
    autofillHints: const [AutofillHints.oneTimeCode],
    inputFormatters: [
      FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩۰-۹]')),
    ],
    onChanged: (v) => onChanged?.call(Validators.digits(v)),
    validator: (v) =>
        Validators.otp(v ?? '') ? null : AppLocaleKey.otpError.tr(),
  );
}
