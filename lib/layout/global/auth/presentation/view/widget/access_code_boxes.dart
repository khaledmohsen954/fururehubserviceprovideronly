import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:futurehube/core/theme/app_color.dart';
import 'package:futurehube/core/utils/validators.dart';
import 'package:material_ui/material_ui.dart';

class AccessCodeBoxes extends StatefulWidget {
  const AccessCodeBoxes(this.controller, {super.key});
  final TextEditingController controller;
  @override
  State<AccessCodeBoxes> createState() => _CodeState();
}

class _CodeState extends State<AccessCodeBoxes> {
  final nodes = List.generate(6, (_) => FocusNode()),
      digits = List.generate(6, (_) => TextEditingController());
  @override
  void dispose() {
    for (final n in nodes) {
      n.dispose();
    }
    for (final t in digits) {
      t.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext c) => FormField<String>(
    validator: (_) => Validators.otp(widget.controller.text)
        ? null
        : AppLocaleKey.otpError.tr(),
    builder: (field) => Column(
      children: [
        Directionality(
          textDirection: ui.TextDirection.ltr,
          child: Row(
            children: [
              for (var i = 0; i < 6; i++)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 2.w),
                    child: TextField(
                      controller: digits[i],
                      focusNode: nodes[i],
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      maxLength: 1,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp('[0-9٠-٩۰-۹]'),
                        ),
                      ],
                      decoration: InputDecoration(
                        counterText: '',
                        contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                      ),
                      onChanged: (v) {
                        widget.controller.text = digits
                            .map((t) => t.text)
                            .join();
                        field.didChange(widget.controller.text);
                        if (v.isNotEmpty && i < 5) {
                          nodes[i + 1].requestFocus();
                        } else if (v.isEmpty && i > 0) {
                          nodes[i - 1].requestFocus();
                        }
                      },
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (field.hasError)
          Text(field.errorText!, style: TextStyle(color: AppColor.error(c))),
      ],
    ),
  );
}
