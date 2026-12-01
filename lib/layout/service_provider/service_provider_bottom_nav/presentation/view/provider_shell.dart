import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:futurehube/core/routes/routes_name.dart';
import 'package:futurehube/core/services/services_locator.dart';
import 'package:futurehube/core/utils/navigator_methods.dart';
import 'package:futurehube/layout/global/auth/data/model/auth_model.dart';
import 'package:futurehube/layout/global/auth/presentation/view/account_screen.dart';
import 'package:futurehube/layout/service_provider/home/presentation/cubit/home_cubit.dart';
import 'package:futurehube/layout/service_provider/home/presentation/view/home_screen.dart';
import 'package:futurehube/layout/service_provider/orders/presentation/cubit/orders_cubit.dart';
import 'package:futurehube/layout/service_provider/orders/presentation/view/orders_screen.dart';
import 'package:futurehube/layout/service_provider/reports/presentation/cubit/reports_cubit.dart';
import 'package:futurehube/layout/service_provider/reports/presentation/view/reports_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/tab_cubit.dart';
import 'widget/provider_nav_bar.dart';

class ProviderShell extends StatelessWidget {
  const ProviderShell({super.key, required this.profile});
  static final shellKey = GlobalKey();
  static void returnToTab(int index) {
    final context = shellKey.currentContext;
    if (context == null) return;
    context.read<TabCubit>().select(index);
    NavigatorMethods.returnTo(RoutesName.account);
  }

  final ProviderProfile profile;
  @override
  Widget build(BuildContext c) {
    final tab = c.watch<TabCubit>().state;
    return Scaffold(
      body: IndexedStack(
        index: tab.index,
        children: [
          BlocProvider(
            create: (_) => sl<HomeCubit>()..refresh(),
            child: HomeScreen(profile: profile),
          ),
          if (tab.visited.contains(1))
            BlocProvider(
              create: (_) => sl<OrdersCubit>()..refresh(),
              child: const OrdersScreen(),
            )
          else
            const SizedBox.shrink(),
          if (tab.visited.contains(2))
            BlocProvider(
              create: (_) => sl<ReportsCubit>()..load(),
              child: const ReportsScreen(),
            )
          else
            const SizedBox.shrink(),
          if (tab.visited.contains(3))
            AccountScreen(profile: profile)
          else
            const SizedBox.shrink(),
        ],
      ),
      bottomNavigationBar: ProviderNavBar(index: tab.index),
    );
  }
}
