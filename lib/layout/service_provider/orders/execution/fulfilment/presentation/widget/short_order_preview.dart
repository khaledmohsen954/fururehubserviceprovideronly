import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:futurehube/core/custom_widgets/custom_app_bar.dart';
import 'package:futurehube/core/custom_widgets/custom_button.dart';
import 'package:futurehube/core/custom_widgets/design_preview_note.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:futurehube/core/routes/routes_name.dart';
import 'package:futurehube/core/utils/app_images.dart';
import 'package:futurehube/core/utils/navigator_methods.dart';
import 'package:futurehube/layout/global/settings/presentation/view/design_gallery.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

class ShortOrderPreview extends StatelessWidget {
  const ShortOrderPreview({super.key});
  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: CustomAppBar(c, titleText: AppLocaleKey.shortJourney.tr()),
    body: SafeArea(
      child: ListView(
        padding: EdgeInsets.all(24.r),
        children: [
          Image.asset(AppImages.fuel, height: 96.r),
          Gap(20.h),
          Text(AppLocaleKey.confirmShort.tr(), textAlign: TextAlign.center),
          Gap(20.h),
          const DesignPreviewNote(),
          Gap(20.h),
          CustomButton(
            label: AppLocaleKey.viewSuccess.tr(),
            onPressed: () => NavigatorMethods.pushNamed(
              RoutesName.successPreview,
              arguments: const DesignRequest(),
            ),
          ),
          TextButton(
            onPressed: () => NavigatorMethods.pushNamed(
              RoutesName.failurePreview,
              arguments: const DesignRequest(),
            ),
            child: Text(AppLocaleKey.viewFailure.tr()),
          ),
        ],
      ),
    ),
  );
}
