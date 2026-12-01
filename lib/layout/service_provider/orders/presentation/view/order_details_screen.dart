import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:futurehube/core/custom_widgets/api_response_widget.dart';
import 'package:futurehube/core/custom_widgets/custom_app_bar.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/model/order_model.dart';
import '../cubit/order_details_cubit.dart';
import 'widget/order_info.dart';

class OrderDetailsScreen extends StatelessWidget {
  const OrderDetailsScreen(this.summary, {super.key});
  final OrderModel summary;
  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: CustomAppBar(c, titleText: AppLocaleKey.details.tr()),
    body: SafeArea(
      child: ApiResponseWidget<OrderModel>(
        state: c.watch<OrderDetailsCubit>().state.order,
        onRetry: () => c.read<OrderDetailsCubit>().load(summary),
        builder: (o) => OrderInfo(o),
      ),
    ),
  );
}
