import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:futurehube/core/custom_widgets/custom_app_bar.dart';
import 'package:futurehube/core/custom_widgets/custom_button.dart';
import 'package:futurehube/core/custom_widgets/design_preview_note.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:futurehube/core/routes/routes_name.dart';
import 'package:futurehube/core/theme/app_color.dart';
import 'package:futurehube/core/theme/app_text_style.dart';
import 'package:futurehube/core/utils/app_images.dart';
import 'package:futurehube/core/utils/feedback_methods.dart';
import 'package:futurehube/core/utils/navigator_methods.dart';
import 'package:futurehube/layout/global/auth/presentation/view/widget/access_code_boxes.dart';
import 'package:futurehube/layout/global/settings/presentation/view/design_gallery.dart';
import 'package:gap/gap.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

enum ServicePreviewStep { details, before, after, code }

class ServiceJourneyPreview extends StatefulWidget {
  const ServiceJourneyPreview({super.key, required this.wash});
  final bool wash;
  @override
  State<ServiceJourneyPreview> createState() => _Journey();
}

class _Journey extends State<ServiceJourneyPreview> {
  ServicePreviewStep step = ServicePreviewStep.details;
  final code = TextEditingController();
  final pictures = <ServicePreviewStep, String>{};
  @override
  void dispose() {
    code.dispose();
    super.dispose();
  }

  Future<void> pick() async {
    final target = step;
    try {
      final photo = await ImagePicker().pickImage(
        source: ImageSource.camera,
        maxWidth: 1000,
        requestFullMetadata: false,
      );
      if (photo != null && mounted) {
        setState(() => pictures[target] = photo.path);
      }
    } on PlatformException {
      if (mounted) FeedbackMethods.toast(AppLocaleKey.photoFailed.tr());
    }
  }

  void next() {
    if (step == ServicePreviewStep.code) {
      NavigatorMethods.pushNamed(
        RoutesName.successPreview,
        arguments: const DesignRequest(),
      );
      return;
    }
    setState(() => step = ServicePreviewStep.values[step.index + 1]);
  }

  @override
  Widget build(BuildContext c) {
    final service = (widget.wash ? AppLocaleKey.carWash : AppLocaleKey.repair)
        .tr();
    final hint = step == ServicePreviewStep.before
        ? (widget.wash ? AppLocaleKey.washBefore : AppLocaleKey.repairBefore)
        : (widget.wash ? AppLocaleKey.washAfter : AppLocaleKey.repairAfter);
    final photo = pictures[step];
    return Scaffold(
      appBar: CustomAppBar(
        c,
        titleText: switch (step) {
          ServicePreviewStep.details => AppLocaleKey.details.tr(),
          ServicePreviewStep.code => AppLocaleKey.otp.tr(),
          _ => AppLocaleKey.vehiclePhoto.tr(),
        },
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(24.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ListView(
                  children: [
                    const DesignPreviewNote(),
                    Gap(12.h),
                    if (step == ServicePreviewStep.details) ...[
                      Card(
                        color: AppColor.card(c),
                        child: ListTile(
                          leading: Image.asset(
                            widget.wash
                                ? AppImages.partnerWash
                                : AppImages.partnerRepair,
                            width: 44.r,
                          ),
                          title: Text(service, style: AppTextStyle.textD16B(c)),
                          subtitle: Text(AppLocaleKey.sampleDate.tr()),
                          trailing: Image.asset(AppImages.plate, width: 68.r),
                        ),
                      ),
                      Gap(14.h),
                      Text(AppLocaleKey.vehicle.tr()),
                      Card(
                        color: AppColor.card(c),
                        child: Column(
                          children: [
                            ListTile(
                              title: Text(AppLocaleKey.vehicleType.tr()),
                              subtitle: Text(AppLocaleKey.sampleVehicle.tr()),
                            ),
                            ListTile(
                              title: Text(AppLocaleKey.plate.tr()),
                              subtitle: Text(AppLocaleKey.samplePlate.tr()),
                            ),
                          ],
                        ),
                      ),
                      Gap(12.h),
                      Text(AppLocaleKey.details.tr()),
                      Card(
                        color: AppColor.card(c),
                        child: ListTile(
                          title: Text(AppLocaleKey.amount.tr()),
                          trailing: Text(AppLocaleKey.sar.tr(args: ['500'])),
                        ),
                      ),
                    ] else if (step == ServicePreviewStep.code) ...[
                      Text(
                        AppLocaleKey.otpPreview.tr(),
                        textAlign: TextAlign.center,
                      ),
                      Gap(20.h),
                      AccessCodeBoxes(code),
                    ] else
                      InkWell(
                        onTap: pick,
                        child: Container(
                          height: 330.h,
                          decoration: BoxDecoration(
                            color: AppColor.card(c),
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (photo == null)
                                Image.asset(
                                  AppImages.serviceVehicle,
                                  width: 126.r,
                                )
                              else
                                Flexible(
                                  child: Image.file(
                                    File(photo),
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              Gap(16.h),
                              Text(hint.tr(), textAlign: TextAlign.center),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              CustomButton(
                label: AppLocaleKey.previewNext.tr(),
                onPressed: next,
              ),
              if (step != ServicePreviewStep.details)
                TextButton(
                  onPressed: () => setState(
                    () => step = ServicePreviewStep.values[step.index - 1],
                  ),
                  child: Text(AppLocaleKey.back.tr()),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
