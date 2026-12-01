import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:futurehube/core/custom_widgets/custom_network_image.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:futurehube/core/routes/routes_name.dart';
import 'package:futurehube/core/theme/app_color.dart';
import 'package:futurehube/core/theme/app_text_style.dart';
import 'package:futurehube/core/utils/app_images.dart';
import 'package:futurehube/core/utils/navigator_methods.dart';
import 'package:futurehube/layout/global/auth/data/model/auth_model.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

class ProviderGreeting extends StatelessWidget {
  const ProviderGreeting({super.key, required this.profile});
  final ProviderProfile profile;
  @override
  Widget build(BuildContext c) => Container(
    padding: EdgeInsetsDirectional.all(24.r),
    color: AppColor.mainColor(c),
    child: Row(
      children: [
        ClipOval(
          child: CustomNetworkImage(url: profile.photo, size: 48.r),
        ),
        Gap(12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppLocaleKey.provider.tr(), style: AppTextStyle.onBrand(c)),
              Text(
                profile.name ?? AppLocaleKey.home.tr(),
                style: AppTextStyle.inverseHeading(c),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: AppLocaleKey.notifications.tr(),
          onPressed: () => NavigatorMethods.pushNamed(RoutesName.alerts),
          icon: SvgPicture.asset(
            AppImages.bell,
            width: 26.r,
            height: 26.r,
            colorFilter: ColorFilter.mode(AppColor.light, BlendMode.srcIn),
          ),
        ),
      ],
    ),
  );
}
