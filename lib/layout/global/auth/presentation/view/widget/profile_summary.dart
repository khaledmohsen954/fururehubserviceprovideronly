import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:futurehube/core/custom_widgets/custom_network_image.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:futurehube/core/theme/app_container_decoration.dart';
import 'package:futurehube/core/theme/app_text_style.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/model/auth_model.dart';

class ProfileSummary extends StatelessWidget {
  const ProfileSummary({super.key, required this.profile});
  final ProviderProfile profile;

  @override
  Widget build(BuildContext c) => Ink(
    decoration: appContainerDecoration(c),
    padding: EdgeInsetsDirectional.all(16.r),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            ClipOval(
              child: CustomNetworkImage(url: profile.photo, size: 54.r),
            ),
            Gap(12.w),
            Expanded(
              child: Text(
                profile.name ?? AppLocaleKey.provider.tr(),
                style: AppTextStyle.textD16B(c),
              ),
            ),
          ],
        ),
        if (profile.phone != null)
          ListTile(
            leading: const Icon(Icons.phone_outlined),
            title: Text(AppLocaleKey.mobile.tr()),
            subtitle: Text(profile.phone!),
          ),
        if (profile.company != null)
          ListTile(
            leading: const Icon(Icons.business_outlined),
            title: Text(AppLocaleKey.company.tr()),
            subtitle: Text(profile.company!),
          ),
      ],
    ),
  );
}
