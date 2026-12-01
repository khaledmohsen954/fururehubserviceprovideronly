import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import 'app_color.dart';

abstract final class AppTextStyle {
  static TextStyle navLabel(BuildContext c, {required bool selected}) =>
      onBrand(c).copyWith(
        fontSize: 11.sp.clamp(11.0, 15.0),
        fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
      );
  static TextStyle onBrand(BuildContext c) =>
      textG14R(c).copyWith(color: Theme.of(c).colorScheme.onPrimary);
  static TextStyle inverseHeading(BuildContext context) =>
      headline(context)
          .copyWith(color: Theme.of(context).colorScheme.onPrimary);
  static TextStyle textD16B(BuildContext c) =>
      Theme.of(c).textTheme.titleMedium!.copyWith(
        fontSize: 16.sp.clamp(15.0, 22.0),
        fontWeight: FontWeight.w700,
        color: AppColor.textColor(c),
      );
  static TextStyle textG14R(BuildContext c) => Theme.of(c).textTheme.bodyMedium!
      .copyWith(
        fontSize: 14.sp.clamp(14.0, 19.0),
        color: AppColor.greyColor(c),
      );
  static TextStyle headline(BuildContext c) =>
      textD16B(c).copyWith(fontSize: 24.sp.clamp(22.0, 34.0), height: 1.5);
  static TextStyle accentHeadline(BuildContext c) =>
      headline(c).copyWith(backgroundColor: AppColor.highlight(c));
  static TextStyle buttonStyle(BuildContext c) =>
      Theme.of(c).textTheme.labelLarge!.copyWith(
        color: Theme.of(c).colorScheme.onPrimary,
        fontWeight: FontWeight.w700,
        fontSize: 14.sp.clamp(14.0, 19.0),
      );
}
