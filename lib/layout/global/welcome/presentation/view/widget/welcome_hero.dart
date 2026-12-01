import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:futurehube/core/theme/app_color.dart';
import 'package:futurehube/core/theme/app_text_style.dart';
import 'package:futurehube/core/utils/app_images.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

class WelcomeHero extends StatelessWidget {
  const WelcomeHero({super.key});

  @override
  Widget build(BuildContext c) => LayoutBuilder(
    builder: (c, b) {
      final width = b.maxWidth;
      return ColoredBox(
        color: AppColor.card(c),
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            PositionedDirectional(
              start: -width * .70,
              end: -width * .50,
              top: width * .02,
              bottom: -width * .57,
              child: Transform.rotate(
                angle: .1487,
                child: Image.asset(
                  AppImages.welcome,
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                ),
              ),
            ),
            Align(
              alignment: AlignmentDirectional.topStart,
              child: Padding(
                padding: EdgeInsetsDirectional.all(20.r),
                child: Row(
                  children: [
                    Image.asset(
                      AppImages.mark,
                      width: 44.r,
                      height: 44.r,
                      excludeFromSemantics: true,
                    ),
                    Gap(6.w),
                    Flexible(
                      child: Text(
                        AppLocaleKey.provider.tr(),
                        style: AppTextStyle.textD16B(c),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}
