import 'package:easy_localization/easy_localization.dart';
import 'package:futurehube/core/custom_widgets/custom_app_bar.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:material_ui/material_ui.dart';

import 'widget/orders_filters.dart';
import 'widget/orders_list.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});
  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: CustomAppBar(c, titleText: AppLocaleKey.orders.tr()),
    body: const SafeArea(
      child: Column(
        children: [
          OrdersFilters(),
          Expanded(child: OrdersList()),
        ],
      ),
    ),
  );
}
