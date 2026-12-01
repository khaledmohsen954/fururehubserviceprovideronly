import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:futurehube/core/custom_widgets/custom_button.dart';
import 'package:futurehube/core/custom_widgets/custom_otp_field.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:futurehube/core/utils/navigator_methods.dart';
import 'package:futurehube/core/utils/validators.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/fulfilment_cubit.dart';

class CompletionCodeSection extends StatefulWidget {
  const CompletionCodeSection(this.cubit, {super.key});
  final FulfilmentCubit cubit;
  @override
  State<CompletionCodeSection> createState() => _CompletionCodeState();
}

class _CompletionCodeState extends State<CompletionCodeSection> {
  final input = TextEditingController();
  Timer? timer;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.cubit.state.resendAt == null) {
        widget.cubit.sendCode();
      }
    });
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted &&
          (widget.cubit.state.resendAt?.isAfter(
                DateTime.now().subtract(const Duration(seconds: 2)),
              ) ??
              false)) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) {
    final cubit = widget.cubit, s = cubit.state;
    final seconds =
        ((s.resendAt?.difference(cubit.clock()).inMilliseconds ?? 0) / 1000)
            .ceil()
            .clamp(0, 120);
    final wait =
        '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CustomOtpField(controller: input, onChanged: (_) => setState(() {})),
        Gap(12.h),
        CustomButton(
          label: AppLocaleKey.finish.tr(),
          cubitState: s.tasks[FulfilTask.complete],
          onPressed: s.busy || s.resendAt == null || !Validators.otp(input.text)
              ? null
              : () => NavigatorMethods.whileLoading(
                  () => cubit.complete(input.text),
                ),
        ),
        TextButton(
          onPressed: s.busy || seconds > 0 ? null : cubit.sendCode,
          child: Text(
            seconds > 0
                ? AppLocaleKey.resendIn.tr(args: [wait])
                : (s.resendAt == null
                          ? AppLocaleKey.sendOtp
                          : AppLocaleKey.resend)
                      .tr(),
          ),
        ),
      ],
    );
  }
}
