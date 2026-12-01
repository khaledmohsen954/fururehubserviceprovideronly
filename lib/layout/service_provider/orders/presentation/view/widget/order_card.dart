import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:futurehube/core/routes/routes_name.dart';
import 'package:futurehube/core/theme/app_color.dart';
import 'package:futurehube/core/theme/app_text_style.dart';
import 'package:futurehube/core/utils/navigator_methods.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/model/order_model.dart';

class OrderCard extends StatelessWidget {
  const OrderCard(this.order, {super.key});
  final OrderModel order;
  @override
  Widget build(BuildContext c) => Card(
    color: AppColor.card(c),
    elevation: 0,
    child: InkWell(
      borderRadius: BorderRadius.circular(14.r),
      onTap: () =>
          NavigatorMethods.pushNamed(RoutesName.orderDetails, arguments: order),
      child: Padding(
        padding: EdgeInsetsDirectional.all(14.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Image.asset(order.group.asset, width: 45.r, height: 45.r),
                Gap(8.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocaleKey.listedOrder.tr(
                          args: [order.reference ?? order.id!],
                        ),
                        style: AppTextStyle.textD16B(c),
                      ),
                      if (order.created case final date?)
                        Text(
                          MaterialLocalizations.of(c).formatMediumDate(date),
                          style: AppTextStyle.textG14R(c),
                        ),
                    ],
                  ),
                ),
                if (order.plate?.isNotEmpty == true)
                  Flexible(child: Text(order.plate!, textAlign: TextAlign.end)),
              ],
            ),
            Gap(8.h),
            Wrap(
              spacing: 12.w,
              children: [
                if (order.total case final total?)
                  Text(AppLocaleKey.sar.tr(args: [total.toStringAsFixed(2)])),
                if (order.quantity case final q?)
                  Text(
                    order.group == OrderGroup.fuel
                        ? AppLocaleKey.litres.tr(args: [q.toString()])
                        : q.toString(),
                  ),
                if (order.statusLabel case final status?)
                  Text(status)
                else if (order.isPending)
                  Text(AppLocaleKey.pending.tr()),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
