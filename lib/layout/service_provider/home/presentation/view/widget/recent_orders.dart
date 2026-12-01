import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:futurehube/core/custom_widgets/api_response_widget.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:futurehube/core/theme/app_text_style.dart';
import 'package:futurehube/layout/service_provider/orders/data/model/order_model.dart';
import 'package:futurehube/layout/service_provider/orders/presentation/view/widget/order_card.dart';
import 'package:futurehube/layout/service_provider/service_provider_bottom_nav/presentation/cubit/tab_cubit.dart';
import 'package:material_ui/material_ui.dart';

import '../../cubit/home_cubit.dart';

class RecentOrders extends StatelessWidget {
  const RecentOrders({super.key});
  @override
  Widget build(BuildContext c) {
    final s = c.watch<HomeCubit>().state;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                AppLocaleKey.activeOrders.tr(),
                style: AppTextStyle.textD16B(c),
              ),
            ),
            TextButton(
              onPressed: () => c.read<TabCubit>().select(1),
              child: Text(AppLocaleKey.viewAll.tr()),
            ),
          ],
        ),
        ApiResponseWidget<OrderPage>(
          state: s.orders,
          onRetry: c.read<HomeCubit>().refreshOrders,
          builder: (page) {
            final rows = page.orders
                .where((o) => s.branch == null || o.branchId == s.branch!.id)
                .take(5);
            return rows.isEmpty
                ? const NoDataWidget()
                : Column(children: [for (final row in rows) OrderCard(row)]);
          },
        ),
      ],
    );
  }
}
