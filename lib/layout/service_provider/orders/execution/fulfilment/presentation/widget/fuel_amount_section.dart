import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:futurehube/core/custom_widgets/custom_form_field.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/model/fuel_draft.dart';

class FuelAmountSection extends StatelessWidget {
  const FuelAmountSection({
    super.key,
    required this.byLitres,
    required this.changeUnit,
    required this.changeValue,
    required this.controller,
    required this.price,
    required this.quote,
  });
  final bool byLitres;
  final ValueChanged<bool> changeUnit;
  final ValueChanged<String> changeValue;
  final TextEditingController controller;
  final num? price;
  final FuelQuote? quote;
  @override
  Widget build(BuildContext c) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        price == null
            ? AppLocaleKey.noPrice.tr()
            : '${AppLocaleKey.unitPrice.tr()} · ${AppLocaleKey.sar.tr(args: [price.toString()])}',
      ),
      Gap(12.h),
      SegmentedButton<bool>(
        segments: [
          ButtonSegment(value: true, label: Text(AppLocaleKey.byLitres.tr())),
          ButtonSegment(value: false, label: Text(AppLocaleKey.byAmount.tr())),
        ],
        selected: {byLitres},
        onSelectionChanged: (v) => changeUnit(v.single),
      ),
      Gap(12.h),
      CustomFormField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        label: (byLitres ? AppLocaleKey.byLitres : AppLocaleKey.byAmount).tr(),
        onChanged: changeValue,
      ),
      if (quote case final q?)
        Padding(
          padding: EdgeInsets.symmetric(vertical: 8.h),
          child: Text(
            byLitres
                ? AppLocaleKey.sar.tr(args: [q.total])
                : AppLocaleKey.litres.tr(args: [q.quantity]),
          ),
        ),
    ],
  );
}
