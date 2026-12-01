import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:futurehube/core/custom_widgets/api_response_widget.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:futurehube/core/theme/app_text_style.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/model/branch_model.dart';
import '../../cubit/home_cubit.dart';

class BranchSection extends StatelessWidget {
  const BranchSection({super.key});
  @override
  Widget build(BuildContext c) {
    final cubit = c.read<HomeCubit>();
    final state = c.watch<HomeCubit>().state;
    return ApiResponseWidget<List<BranchModel>>(
      state: state.branches,
      onRetry: cubit.refreshBranches,
      builder: (list) {
        if (list.isEmpty) {
          return NoDataWidget(message: AppLocaleKey.noAssignedBranches.tr());
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<String>(
              key: ValueKey(state.branch?.id),
              initialValue: state.branch?.id ?? '',
              isExpanded: true,
              decoration: InputDecoration(labelText: AppLocaleKey.branch.tr()),
              items: [
                DropdownMenuItem(
                  value: '',
                  child: Text(AppLocaleKey.allBranches.tr()),
                ),
                for (final b in list)
                  DropdownMenuItem(
                    value: b.id,
                    child: Text(b.name, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (id) =>
                  cubit.select(list.where((b) => b.id == id).firstOrNull),
            ),
            if (state.branch?.balance case final balance?)
              Text(
                '${AppLocaleKey.stationBalance.tr()} · ${AppLocaleKey.sar.tr(args: [balance.toStringAsFixed(2)])}',
                style: AppTextStyle.textG14R(c),
              ),
          ],
        );
      },
    );
  }
}
