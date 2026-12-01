import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:futurehube/core/network/json_values.dart';
import 'package:futurehube/core/theme/app_text_style.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/model/scan_result.dart';

class VehicleSelection extends StatelessWidget {
  const VehicleSelection({
    super.key,
    required this.scan,
    required this.driver,
    required this.fuel,
    required this.balance,
    required this.remainingLitres,
    required this.onDriver,
    required this.onFuel,
  });
  final ScanResult scan;
  final JsonMap? driver, fuel;
  final num? balance, remainingLitres;
  final ValueChanged<JsonMap> onDriver, onFuel;
  @override
  Widget build(BuildContext c) {
    final lang = c.locale.languageCode, vehicle = scan.vehicle ?? {};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          [
            JsonValues.text(vehicle['plate_letters']),
            JsonValues.text(vehicle['plate_number'] ?? vehicle['id']),
            JsonValues.label(vehicle['brand'], lang),
            JsonValues.label(vehicle['color'], lang),
          ].nonNulls.join(' · '),
          style: AppTextStyle.headline(c),
        ),
        Gap(12.h),
        Text(AppLocaleKey.selectDriver.tr(), style: AppTextStyle.textD16B(c)),
        if (scan.drivers.isEmpty) Text(AppLocaleKey.noDriver.tr()),
        for (final d in scan.drivers)
          Card(
            child: ListTile(
              selected: identical(d, driver),
              leading: Icon(
                identical(d, driver)
                    ? Icons.check_circle
                    : Icons.person_outline,
              ),
              title: Text(
                JsonValues.label(d['name'], lang) ??
                    JsonValues.text(d['id']) ??
                    '',
              ),
              subtitle: Text(
                [
                  JsonValues.text(d['mobile']),
                  JsonValues.label(d['company_name'], lang),
                ].nonNulls.join(' · '),
              ),
              onTap: () => onDriver(d),
            ),
          ),
        if (balance case final value?)
          Text(
            '${AppLocaleKey.available.tr()} · ${AppLocaleKey.sar.tr(args: [value.toStringAsFixed(2)])}',
          ),
        Gap(14.h),
        Text(AppLocaleKey.fuelType.tr(), style: AppTextStyle.textD16B(c)),
        if (scan.fuels.isEmpty) Text(AppLocaleKey.noFuel.tr()),
        Wrap(
          spacing: 8.r,
          children: [
            for (final f in scan.fuels)
              ChoiceChip(
                label: Text(
                  JsonValues.label(
                        f['name'] ??
                            f['fuel_name'] ??
                            JsonValues.object(f['fuel'])['name'],
                        lang,
                      ) ??
                      JsonValues.text(f['fuel_id'] ?? f['id']) ??
                      '',
                ),
                selected: identical(f, fuel),
                onSelected: (_) => onFuel(f),
              ),
          ],
        ),
        if (remainingLitres case final value?)
          Text(AppLocaleKey.litres.tr(args: [value.toString()])),
      ],
    );
  }
}
