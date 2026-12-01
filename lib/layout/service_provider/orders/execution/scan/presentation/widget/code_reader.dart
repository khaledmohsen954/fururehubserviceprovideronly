import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:futurehube/core/custom_widgets/custom_button.dart';
import 'package:futurehube/core/custom_widgets/custom_form_field.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:futurehube/core/routes/routes_name.dart';
import 'package:futurehube/core/theme/app_text_style.dart';
import 'package:futurehube/core/utils/navigator_methods.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../cubit/scan_cubit.dart';

class CodeReader extends StatefulWidget {
  const CodeReader({super.key});
  @override
  State<CodeReader> createState() => _ReaderState();
}

class _ReaderState extends State<CodeReader> {
  final text = TextEditingController();
  bool camera = true, vehicleOnly = false;
  @override
  void dispose() {
    text.dispose();
    super.dispose();
  }

  void resolve(String value) {
    if (value.trim().isEmpty) return;
    final cubit = context.read<ScanCubit>();
    if (cubit.state.result.isLoading) return;
    // Remove the camera preview before the request. Repeated frames cannot open duplicate routes.
    setState(() {
      camera = false;
      text.text = value;
    });
    cubit.lookup(
      value,
      vehicleOnly: vehicleOnly,
      onResolved: (r) {
        if (!mounted) return;
        final o = r.order;
        if (o != null) {
          NavigatorMethods.pushReplacementNamed(
            RoutesName.orderDetails,
            arguments: o,
          );
        } else {
          NavigatorMethods.pushReplacementNamed(
            RoutesName.vehicle,
            arguments: r,
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext c) {
    final s = c.watch<ScanCubit>().state;
    return ListView(
      padding: EdgeInsetsDirectional.all(20.r),
      children: [
        SegmentedButton<bool>(
          segments: [
            ButtonSegment(value: true, label: Text(AppLocaleKey.scanQR.tr())),
            ButtonSegment(value: false, label: Text(AppLocaleKey.manual.tr())),
          ],
          selected: {camera},
          onSelectionChanged: s.result.isLoading
              ? null
              : (v) => setState(() => camera = v.single),
        ),
        SwitchListTile.adaptive(
          value: vehicleOnly,
          onChanged: s.result.isLoading
              ? null
              : (v) => setState(() => vehicleOnly = v),
          title: Text(
            (vehicleOnly
                    ? AppLocaleKey.existingVehicleQR
                    : AppLocaleKey.generalQR)
                .tr(),
          ),
        ),
        Gap(18.h),
        if (camera)
          AspectRatio(
            aspectRatio: 1,
            child: MobileScanner(
              onDetect: (capture) {
                final value = capture.barcodes
                    .map((v) => v.rawValue)
                    .nonNulls
                    .where((v) => v.trim().isNotEmpty)
                    .firstOrNull;
                if (value != null) resolve(value);
              },
              errorBuilder: (context, _) => Center(
                child: Text(
                  AppLocaleKey.allowCamera.tr(),
                  style: AppTextStyle.textG14R(context),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          )
        else ...[
          CustomFormField(label: AppLocaleKey.code.tr(), controller: text),
          Gap(16.h),
          CustomButton(
            label: AppLocaleKey.lookup.tr(),
            cubitState: s.result,
            onPressed: () => resolve(text.text),
          ),
        ],
        if (s.result.error case final error?)
          Text(
            error.serverText ? error.errMessage : error.errMessage.tr(),
            style: AppTextStyle.textG14R(c),
          ),
      ],
    );
  }
}
