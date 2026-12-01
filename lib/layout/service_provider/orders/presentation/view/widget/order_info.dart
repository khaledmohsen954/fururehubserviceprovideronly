import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:futurehube/core/theme/app_text_style.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/model/order_model.dart';

class OrderInfo extends StatelessWidget {
  const OrderInfo(this.order, {super.key});
  final OrderModel order;
  @override
  Widget build(BuildContext c) {
    final o = order;
    final rows = <String, String?>{
      AppLocaleKey.reference: o.reference ?? o.id,
      AppLocaleKey.plate: o.plate,
      AppLocaleKey.fuelType: o.fuel,
      AppLocaleKey.quantity: o.quantity?.toString(),
      AppLocaleKey.amount: o.total == null
          ? null
          : AppLocaleKey.sar.tr(args: [o.total!.toStringAsFixed(2)]),
      AppLocaleKey.status:
          o.statusLabel ?? (o.isPending ? AppLocaleKey.pending.tr() : o.status),
      AppLocaleKey.date: o.created == null
          ? null
          : MaterialLocalizations.of(c).formatFullDate(o.created!),
    };
    return ListView(
      padding: EdgeInsetsDirectional.all(20.r),
      children: [
        Image.asset(o.group.asset, height: 76.r),
        Gap(10.h),
        Text(o.group.label.tr(), style: AppTextStyle.headline(c)),
        for (final e in rows.entries.where((v) => v.value?.isNotEmpty == true))
          ListTile(
            title: Text(e.key.tr(), style: AppTextStyle.textG14R(c)),
            subtitle: Text(e.value!, style: AppTextStyle.textD16B(c)),
          ),
      ],
    );
  }
}
