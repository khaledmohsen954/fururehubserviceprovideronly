import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:futurehube/core/custom_widgets/api_response_widget.dart';
import 'package:futurehube/core/custom_widgets/custom_loading.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:futurehube/core/network/status_state.dart';
import 'package:futurehube/core/theme/app_color.dart';
import 'package:futurehube/core/theme/app_text_style.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/model/report_model.dart';
import '../../cubit/reports_cubit.dart';

class ReportRows extends StatelessWidget {
  const ReportRows({super.key});
  @override
  Widget build(BuildContext c) {
    final cubit = c.read<ReportsCubit>(),
        s = c.watch<ReportsCubit>().state,
        report = s.data.data;
    if (report == null || report.rows.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: ApiResponseWidget<ReportPage>(
          state: s.data,
          onRetry: cubit.load,
          builder: (_) => NoDataWidget(message: AppLocaleKey.noReports.tr()),
        ),
      );
    }
    final byDay = <DateTime?, List<ReportRow>>{};
    for (final row in report.rows) {
      byDay
          .putIfAbsent(
            row.date == null ? null : DateUtils.dateOnly(row.date!),
            () => [],
          )
          .add(row);
    }
    final dates = byDay.keys.toList()
      ..sort(
        (a, b) => a == null
            ? (b == null ? 0 : 1)
            : b == null
            ? -1
            : b.compareTo(a),
      );
    final widgets = <Widget>[];
    for (final day in dates) {
      final items = byDay[day]!;
      final totals = items.map((r) => r.total).nonNulls;
      widgets.add(
        Padding(
          padding: EdgeInsetsDirectional.symmetric(vertical: 8.h),
          child: Text(
            [
              if (day != null) MaterialLocalizations.of(c).formatFullDate(day),
              if (totals.isNotEmpty)
                AppLocaleKey.sar.tr(
                  args: [
                    totals.fold<num>(0, (a, b) => a + b).toStringAsFixed(2),
                  ],
                ),
            ].join(' · '),
            style: AppTextStyle.textD16B(c),
          ),
        ),
      );
      for (final r in items) {
        widgets.add(
          Card(
            color: AppColor.card(c),
            elevation: 0,
            child: ListTile(
              title: Text(
                r.name ?? s.kind.label.tr(),
                style: AppTextStyle.textD16B(c),
              ),
              subtitle: Wrap(
                spacing: 12.w,
                children: [
                  if (r.count != null)
                    Text('${AppLocaleKey.orderCount.tr()} · ${r.count}'),
                  if (r.quantity != null)
                    Text('${AppLocaleKey.quantity.tr()} · ${r.quantity}'),
                  if (r.total != null)
                    Text(
                      AppLocaleKey.sar.tr(args: [r.total!.toStringAsFixed(2)]),
                    ),
                ],
              ),
            ),
          ),
        );
      }
    }
    if (report.hasMore) {
      widgets.add(
        s.more.status == RequestStatus.loading
            ? const Center(child: CustomLoading())
            : TextButton(
                onPressed: cubit.next,
                child: Text(
                  (s.more.error == null
                          ? AppLocaleKey.nextPage
                          : AppLocaleKey.retry)
                      .tr(),
                ),
              ),
      );
    }
    return SliverPadding(
      padding: EdgeInsetsDirectional.symmetric(horizontal: 16.w),
      sliver: SliverList.list(children: widgets),
    );
  }
}
