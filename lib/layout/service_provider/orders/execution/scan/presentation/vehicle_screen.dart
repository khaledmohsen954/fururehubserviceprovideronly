import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:futurehube/core/custom_widgets/custom_app_bar.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:futurehube/core/network/json_values.dart';
import 'package:futurehube/core/theme/app_text_style.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../data/model/scan_result.dart';

class VehicleScreen extends StatelessWidget {
  const VehicleScreen(this.scan, {super.key});
  final ScanResult scan;
  @override
  Widget build(BuildContext c) {
    final lang = c.locale.languageCode, v = scan.vehicle ?? {};
    return Scaffold(
      appBar: CustomAppBar(c, titleText: AppLocaleKey.vehicle.tr()),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsetsDirectional.all(20.r),
          children: [
            Text(
              JsonValues.text(v['plate_number'] ?? v['id']) ??
                  AppLocaleKey.vehicle.tr(),
              style: AppTextStyle.headline(c),
            ),
            Gap(14.h),
            Text(AppLocaleKey.drivers.tr(), style: AppTextStyle.textD16B(c)),
            if (scan.drivers.isEmpty) Text(AppLocaleKey.noDriver.tr()),
            for (final d in scan.drivers)
              ListTile(
                leading: const Icon(Icons.person_outline),
                title: Text(
                  JsonValues.label(d['name'], lang) ??
                      JsonValues.text(d['id']) ??
                      '',
                ),
                subtitle: Text(JsonValues.text(d['mobile']) ?? ''),
              ),
            Gap(12.h),
            Text(AppLocaleKey.fuelType.tr(), style: AppTextStyle.textD16B(c)),
            if (scan.fuels.isEmpty) Text(AppLocaleKey.noFuel.tr()),
            for (final f in scan.fuels)
              ListTile(
                leading: const Icon(Icons.local_gas_station_outlined),
                title: Text(
                  JsonValues.label(f['name'] ?? f['fuel_name'], lang) ??
                      JsonValues.text(f['id']) ??
                      '',
                ),
              ),
          ],
        ),
      ),
    );
  }
}
