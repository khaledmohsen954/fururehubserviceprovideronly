import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/model/order_model.dart';
import '../../cubit/orders_cubit.dart';

class OrdersFilters extends StatelessWidget {
  const OrdersFilters({super.key});
  @override
  Widget build(BuildContext c) {
    final cubit = c.read<OrdersCubit>(), s = c.watch<OrdersCubit>().state;
    return Padding(
      padding: EdgeInsetsDirectional.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<OrderGroup>(
            showSelectedIcon: false,
            segments: [
              for (final g in OrderGroup.values)
                ButtonSegment(value: g, label: Text(g.label.tr())),
            ],
            selected: {s.group},
            onSelectionChanged: (v) =>
                cubit.refresh(group: v.single, pending: false),
          ),
          Wrap(
            spacing: 8.w,
            children: [
              for (final filter in [false, true])
                ChoiceChip(
                  label: Text(
                    (filter ? AppLocaleKey.pending : AppLocaleKey.all).tr(),
                  ),
                  selected: s.pending == filter,
                  onSelected: (_) => cubit.refresh(pending: filter),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
