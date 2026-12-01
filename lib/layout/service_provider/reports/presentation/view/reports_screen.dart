import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:futurehube/core/custom_widgets/custom_app_bar.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/reports_cubit.dart';
import 'widget/report_filters.dart';
import 'widget/report_rows.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});
  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: CustomAppBar(c, titleText: AppLocaleKey.reports.tr()),
    body: SafeArea(
      child: RefreshIndicator(
        onRefresh: c.read<ReportsCubit>().load,
        child: const CustomScrollView(
          physics: AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: ReportFilters()),
            ReportRows(),
          ],
        ),
      ),
    ),
  );
}
