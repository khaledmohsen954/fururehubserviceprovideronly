import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:futurehube/core/custom_widgets/custom_button.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:futurehube/core/theme/app_color.dart';
import 'package:futurehube/core/theme/app_text_style.dart';
import 'package:futurehube/core/utils/app_images.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

class OrderOutcomeScreen extends StatelessWidget {
  const OrderOutcomeScreen({
    super.key,
    required this.success,
    required this.onDone,
    this.message,
    this.onRetry,
    this.preview = false,
  });
  final bool success, preview;
  final VoidCallback onDone;
  final VoidCallback? onRetry;
  final String? message;
  @override
  Widget build(BuildContext c) => Scaffold(
    backgroundColor: success ? AppColor.outcomeGreen : AppColor.outcomeRed,
    body: SafeArea(
      child: Padding(
        padding: EdgeInsets.all(24.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (preview)
              Text(
                AppLocaleKey.designReview.tr(),
                textAlign: TextAlign.center,
                style: AppTextStyle.onBrand(c),
              ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      SvgPicture.asset(
                        success
                            ? AppImages.outcomeSuccess
                            : AppImages.outcomeFailure,
                        width: 136.r,
                        height: 136.r,
                      ),
                      Gap(32.h),
                      Text(
                        (success
                                ? AppLocaleKey.success
                                : AppLocaleKey.outcomeFailed)
                            .tr(),
                        style: AppTextStyle.onBrand(c)
                            .copyWith(fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                      Gap(8.h),
                      Text(
                        message ??
                            (success
                                    ? AppLocaleKey.outcomeHint
                                    : AppLocaleKey.requestFailed)
                                .tr(),
                        style: AppTextStyle.onBrand(c),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (onRetry != null) ...[
              FilledButton.tonal(
                onPressed: onRetry,
                child: Text(AppLocaleKey.retry.tr()),
              ),
              Gap(8.h),
            ],
            CustomButton(
              label:
                  (preview ? AppLocaleKey.previewEnd : AppLocaleKey.returnHome)
                      .tr(),
              onPressed: onDone,
            ),
          ],
        ),
      ),
    ),
  );
}
