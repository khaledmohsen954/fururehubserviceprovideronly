import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'app_color.dart';

BoxDecoration appContainerDecoration(BuildContext c) => BoxDecoration(
  color: AppColor.card(c),
  borderRadius: BorderRadius.circular(16.r),
);
