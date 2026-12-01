import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/model/report_model.dart';
import '../../cubit/reports_cubit.dart';

class ReportFilters extends StatefulWidget {
  const ReportFilters({super.key});
  @override
  State<ReportFilters> createState() => _FiltersState();
}

class _FiltersState extends State<ReportFilters> {
  final employee = TextEditingController();
  @override
  void dispose() {
    employee.dispose();
    super.dispose();
  }

  Future<void> choose(Period p) async {
    final c = context,
        cubit = c.read<ReportsCubit>(),
        now = DateUtils.dateOnly(DateTime.now());
    DateTime start = now, end = now;
    if (p == Period.custom) {
      final range = await showDateRangePicker(
        context: c,
        firstDate: DateTime(2020),
        lastDate: now,
      );
      if (range == null || !mounted) return;
      start = range.start;
      end = range.end;
    }
    if (p == Period.week) start = DateUtils.addDaysToDate(now, -6);
    if (p == Period.month) start = DateUtils.addDaysToDate(now, -29);
    await cubit.load(period: p, from: start, to: end);
  }

  @override
  Widget build(BuildContext c) {
    final cubit = c.read<ReportsCubit>(), s = c.watch<ReportsCubit>().state;
    return Padding(
      padding: EdgeInsetsDirectional.all(16.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DropdownButtonFormField<ReportKind>(
            initialValue: s.kind,
            isExpanded: true,
            decoration: InputDecoration(labelText: AppLocaleKey.reports.tr()),
            items: [
              for (final kind in ReportKind.values)
                DropdownMenuItem(value: kind, child: Text(kind.label.tr())),
            ],
            onChanged: (v) {
              if (v != null) cubit.load(kind: v);
            },
          ),
          if (s.kind == ReportKind.employees)
            Wrap(
              spacing: 6.w,
              children: [
                for (final p in Period.values)
                  ChoiceChip(
                    label: Text(p.label.tr()),
                    selected: s.period == p,
                    onSelected: (_) => choose(p),
                  ),
              ],
            )
          else ...[
            TextButton.icon(
              icon: const Icon(Icons.calendar_month),
              label: Text(MaterialLocalizations.of(c).formatMediumDate(s.to)),
              onPressed: () async {
                final selected = await showDatePicker(
                  context: c,
                  initialDate: s.to,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (mounted && selected != null) {
                  await cubit.load(
                    to: selected,
                    from: selected,
                    period: Period.day,
                  );
                }
              },
            ),
            TextField(
              controller: employee,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                labelText: AppLocaleKey.employeeId.tr(),
                suffixIcon: IconButton(
                  tooltip: AppLocaleKey.apply.tr(),
                  icon: const Icon(Icons.check),
                  onPressed: () => cubit.load(employeeId: employee.text.trim()),
                ),
              ),
              onSubmitted: (v) => cubit.load(employeeId: v.trim()),
            ),
          ],
        ],
      ),
    );
  }
}
