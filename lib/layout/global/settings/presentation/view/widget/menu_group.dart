import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:futurehube/core/theme/app_color.dart';
import 'package:futurehube/core/theme/app_text_style.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

class MenuGroup extends StatelessWidget {
  const MenuGroup(this.title, this.items, {super.key});
  final String title;
  final List<(String, String, VoidCallback)> items;
  @override
  Widget build(BuildContext c) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(title.tr(), style: AppTextStyle.textG14R(c)),
      Gap(8.h),
      Material(
        color: AppColor.card(c),
        borderRadius: BorderRadius.circular(16.r),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            for (final (label, asset, onTap) in items)
              ListTile(
                leading: asset.endsWith('.svg')
                    ? SvgPicture.asset(asset, width: 24.r, height: 24.r)
                    : Image.asset(asset, width: 24.r, height: 24.r),
                title: Text(label.tr()),
                trailing: const Icon(Icons.navigate_next),
                onTap: onTap,
              ),
          ],
        ),
      ),
    ],
  );
}
