import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:futurehube/core/custom_widgets/custom_app_bar.dart';
import 'package:futurehube/core/custom_widgets/custom_button.dart';
import 'package:futurehube/core/custom_widgets/custom_loading.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:futurehube/core/routes/routes_name.dart';
import 'package:futurehube/core/services/photo_evidence.dart';
import 'package:futurehube/core/theme/app_color.dart';
import 'package:futurehube/core/theme/app_text_style.dart';
import 'package:futurehube/core/utils/navigator_methods.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/model/order_model.dart';
import 'cubit/fulfilment_cubit.dart';
import 'widget/completion_code_section.dart';
import 'widget/order_outcome_screen.dart';

class FulfilmentScreen extends StatelessWidget {
  const FulfilmentScreen(this.order, {super.key});
  final OrderModel order;
  static Future<void> _photo(
    BuildContext c,
    String key,
    Future<void> Function(CapturedPhoto) submit,
  ) async {
    final photo = await NavigatorMethods.pushNamed<CapturedPhoto>(
      RoutesName.capture,
      arguments: key,
    );
    if (photo == null) return;
    try {
      if (c.mounted) await NavigatorMethods.whileLoading(() => submit(photo));
    } finally {
      await photo.discard();
    }
  }

  static Future<void> _cancel(BuildContext c, FulfilmentCubit cubit) async {
    final confirmed = await showDialog<bool>(
      context: c,
      builder: (d) => AlertDialog(
        title: Text(AppLocaleKey.confirmCancel.tr()),
        actions: [
          TextButton(
            onPressed: () => NavigatorMethods.back(false),
            child: Text(AppLocaleKey.back.tr()),
          ),
          FilledButton(
            onPressed: () => NavigatorMethods.back(true),
            child: Text(AppLocaleKey.cancelOrder.tr()),
          ),
        ],
      ),
    );
    if (confirmed == true && c.mounted) {
      await NavigatorMethods.whileLoading(cubit.cancel);
    }
  }

  static void _done() =>
      NavigatorMethods.pushNamedAndRemoveUntil(RoutesName.splash);
  @override
  Widget build(BuildContext c) {
    final cubit = c.watch<FulfilmentCubit>(),
        s = cubit.state,
        f = s.feedback.error;
    final title = switch (s.step) {
      FulfilStep.plate => AppLocaleKey.capturePlate,
      FulfilStep.code => AppLocaleKey.otp,
      FulfilStep.pump => AppLocaleKey.capturePump,
      FulfilStep.completed => AppLocaleKey.success,
      FulfilStep.cancelled => AppLocaleKey.cancelled,
      _ => AppLocaleKey.details,
    };
    if (s.step == FulfilStep.completed) {
      return OrderOutcomeScreen(success: true, onDone: _done);
    }
    if (s.step == FulfilStep.review) {
      return OrderOutcomeScreen(
        success: false,
        onDone: _done,
        message: AppLocaleKey.checkOrders.tr(),
      );
    }
    return PopScope(
      canPop: !s.busy,
      child: Scaffold(
        appBar: CustomAppBar(c, titleText: title.tr()),
        body: SafeArea(
          child: ListView(
            padding: EdgeInsets.all(20.r),
            children: [
              Icon(
                s.step == FulfilStep.completed
                    ? Icons.check_circle_outline
                    : s.step == FulfilStep.code
                    ? Icons.sms_outlined
                    : Icons.local_gas_station_outlined,
                size: 64.r,
                color: AppColor.mainColor(c),
              ),
              Gap(16.h),
              Text(
                order.reference ?? order.id ?? '',
                style: AppTextStyle.headline(c),
                textAlign: TextAlign.center,
              ),
              if (order.plate?.isNotEmpty == true)
                Text(order.plate!, textAlign: TextAlign.center),
              Gap(22.h),
              switch (s.step) {
                FulfilStep.checking => const Center(child: CustomLoading()),
                FulfilStep.pending => CustomButton(
                  label: AppLocaleKey.receive.tr(),
                  cubitState: s.tasks[FulfilTask.receive],
                  onPressed: s.busy
                      ? null
                      : () => NavigatorMethods.whileLoading(cubit.receive),
                ),
                FulfilStep.plate => CustomButton(
                  label: AppLocaleKey.capturePlate.tr(),
                  cubitState: s.tasks[FulfilTask.plate],
                  onPressed: s.busy
                      ? null
                      : () => _photo(
                          c,
                          AppLocaleKey.capturePlate,
                          cubit.verifyPlate,
                        ),
                ),
                FulfilStep.code => CompletionCodeSection(cubit),
                FulfilStep.pump => Column(
                  children: [
                    Text(AppLocaleKey.pumpHint.tr()),
                    Gap(12.h),
                    CustomButton(
                      label: AppLocaleKey.capturePump.tr(),
                      cubitState: s.tasks[FulfilTask.pump],
                      onPressed: s.busy
                          ? null
                          : () => _photo(
                              c,
                              AppLocaleKey.capturePump,
                              cubit.upload,
                            ),
                    ),
                  ],
                ),
                FulfilStep.shortOrder => Text(
                  AppLocaleKey.shortUnconfirmed.tr(),
                ),
                FulfilStep.review => Text(AppLocaleKey.checkOrders.tr()),
                FulfilStep.readOnly => Text(
                  (order.reference == null
                          ? AppLocaleKey.missingRef
                          : AppLocaleKey.invalidOrder)
                      .tr(),
                ),
                FulfilStep.completed || FulfilStep.cancelled => Text(
                  title.tr(),
                  textAlign: TextAlign.center,
                  style: AppTextStyle.textD16B(c),
                ),
              },
              if (f != null)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  child: Text(f.serverText ? f.errMessage : f.errMessage.tr()),
                ),
              if ([
                FulfilStep.pending,
                FulfilStep.plate,
                FulfilStep.code,
                FulfilStep.shortOrder,
              ].contains(s.step))
                TextButton(
                  onPressed: s.busy ? null : () => _cancel(c, cubit),
                  child: Text(AppLocaleKey.cancelOrder.tr()),
                ),
              if ([
                FulfilStep.completed,
                FulfilStep.cancelled,
                FulfilStep.review,
              ].contains(s.step))
                CustomButton(
                  label:
                      (s.step == FulfilStep.review
                              ? AppLocaleKey.checkResult
                              : AppLocaleKey.done)
                          .tr(),
                  onPressed: _done,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
