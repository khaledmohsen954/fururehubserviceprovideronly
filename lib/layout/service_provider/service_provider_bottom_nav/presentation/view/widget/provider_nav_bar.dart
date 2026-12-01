import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:futurehube/core/extension/context_extension.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:futurehube/core/routes/routes_name.dart';
import 'package:futurehube/core/theme/app_color.dart';
import 'package:futurehube/core/theme/app_text_style.dart';
import 'package:futurehube/core/utils/app_images.dart';
import 'package:futurehube/core/utils/navigator_methods.dart';
import 'package:material_ui/material_ui.dart';

import '../../cubit/tab_cubit.dart';

class ProviderNavBar extends StatelessWidget {
  const ProviderNavBar({super.key, required this.index, this.onTab});
  final ValueChanged<int>? onTab;
  final int index;
  static const _labels = [
        AppLocaleKey.home,
        AppLocaleKey.orders,
        AppLocaleKey.reports,
        AppLocaleKey.more,
      ],
      _icons = [
        AppImages.homeTab,
        AppImages.ordersTab,
        AppImages.reportsTab,
        AppImages.menuTab,
      ];
  @override
  Widget build(BuildContext context) {
    final rtl = context.isRTL(), tabs = rtl ? [3, 2, 1, 0] : [0, 1, 2, 3];
    Widget destination(int n) => Expanded(
      child: Semantics(
        button: true,
        selected: n == index,
        child: InkWell(
          onTap: () =>
              onTab == null ? context.read<TabCubit>().select(n) : onTab!(n),
          child: Padding(
            padding: EdgeInsetsDirectional.symmetric(vertical: 8.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.asset(
                  _icons[n],
                  width: 22.r,
                  height: 22.r,
                  colorFilter: ColorFilter.mode(
                    AppColor.background(context),
                    BlendMode.srcIn,
                  ),
                ),
                Text(
                  _labels[n].tr(),
                  style: AppTextStyle.navLabel(context, selected: n == index),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return Material(
      color: AppColor.mainColor(context),
      borderRadius: BorderRadius.vertical(top: Radius.circular(18.r)),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            destination(tabs[0]),
            destination(tabs[1]),
            Tooltip(
              message: AppLocaleKey.scan.tr(),
              child: IconButton.filledTonal(
                style: IconButton.styleFrom(
                  backgroundColor: AppColor.background(context),
                ),
                onPressed: () => NavigatorMethods.pushNamed(RoutesName.scan),
                icon: Image.asset(AppImages.mark, width: 38.r, height: 38.r),
              ),
            ),
            destination(tabs[2]),
            destination(tabs[3]),
          ],
        ),
      ),
    );
  }
}
