import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:futurehube/core/custom_widgets/custom_button.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:futurehube/core/routes/routes_name.dart';
import 'package:futurehube/core/utils/navigator_methods.dart';
import 'package:futurehube/layout/global/auth/data/model/auth_model.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/home_cubit.dart';
import 'widget/branch_section.dart';
import 'widget/provider_greeting.dart';
import 'widget/recent_orders.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.profile});
  final ProviderProfile profile;
  @override
  Widget build(BuildContext c) => Scaffold(
    body: SafeArea(
      child: RefreshIndicator(
        onRefresh: c.read<HomeCubit>().refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            ProviderGreeting(profile: profile),
            Padding(
              padding: EdgeInsetsDirectional.all(20.r),
              child: const BranchSection(),
            ),
            Padding(
              padding: EdgeInsetsDirectional.symmetric(horizontal: 20.w),
              child: CustomButton(
                label: AppLocaleKey.scan.tr(),
                onPressed: () => NavigatorMethods.pushNamed(RoutesName.scan),
              ),
            ),
            Gap(4.h),
            Padding(
              padding: EdgeInsetsDirectional.symmetric(horizontal: 20.w),
              child: const RecentOrders(),
            ),
          ],
        ),
      ),
    ),
  );
}
