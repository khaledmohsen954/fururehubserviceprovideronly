import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:futurehube/core/theme/app_color.dart';
import 'package:futurehube/core/theme/app_text_style.dart';
import 'package:futurehube/core/utils/app_images.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key});

  @override
  Widget build(BuildContext c) => Container(
    color: AppColor.mainColor(c),
    width: double.infinity,
    padding: EdgeInsetsDirectional.fromSTEB(24.w, 24.h, 24.w, 24.h),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Image.asset(
          AppImages.wordmark,
          width: 90.r,
          height: 40.r,
          fit: BoxFit.cover,
          excludeFromSemantics: true,
        ),
        Gap(6.h),
        Text(AppLocaleKey.signIn.tr(), style: AppTextStyle.inverseHeading(c)),
      ],
    ),
  );
}
