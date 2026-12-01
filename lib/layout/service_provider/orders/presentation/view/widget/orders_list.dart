import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:futurehube/core/custom_widgets/api_response_widget.dart';
import 'package:futurehube/core/custom_widgets/custom_loading.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/model/order_model.dart';
import '../../cubit/orders_cubit.dart';
import 'order_card.dart';

class OrdersList extends StatelessWidget {
  const OrdersList({super.key});
  @override
  Widget build(BuildContext c) {
    final cubit = c.read<OrdersCubit>(), s = c.watch<OrdersCubit>().state;
    return ApiResponseWidget<OrderPage>(
      state: s.rows,
      onRetry: cubit.refresh,
      builder: (p) {
        final rows = p.orders.where((o) => !s.pending || o.isPending).toList();
        return NotificationListener<ScrollNotification>(
          onNotification: (n) {
            if (n.metrics.axis == Axis.vertical &&
                n.metrics.extentAfter < 200.h &&
                s.more.error == null) {
              cubit.nextPage();
            }
            return false;
          },
          child: RefreshIndicator(
            onRefresh: cubit.refresh,
            child: ListView.builder(
              key: PageStorageKey(s.group),
              padding: EdgeInsetsDirectional.all(16.r),
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: rows.length + 1,
              itemBuilder: (c, i) {
                if (i < rows.length) return OrderCard(rows[i]);
                return Column(
                  children: [
                    if (rows.isEmpty) const NoDataWidget(),
                    if (s.more.isLoading)
                      const CustomLoading()
                    else if (p.hasMore)
                      TextButton(
                        onPressed: cubit.nextPage,
                        child: Text(
                          (s.more.error == null
                                  ? AppLocaleKey.nextPage
                                  : AppLocaleKey.retry)
                              .tr(),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}
