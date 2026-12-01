import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:futurehube/core/custom_widgets/api_response_widget.dart';
import 'package:futurehube/core/custom_widgets/custom_loading.dart';
import 'package:futurehube/core/routes/routes_name.dart';
import 'package:futurehube/core/utils/navigator_methods.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/auth_cubit.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});
  static void ready(bool signedIn) => NavigatorMethods.pushNamedAndRemoveUntil(
    signedIn ? RoutesName.account : RoutesName.welcome,
  );

  @override
  Widget build(BuildContext c) => Scaffold(
    body: BlocBuilder<AuthCubit, AuthState>(
      builder: (c, state) {
        final e = state.session.error;
        if (e != null) {
          return ExceptionWidget(
            message: e.serverText ? e.errMessage : e.errMessage.tr(),
            onRetry: () => c.read<AuthCubit>().restore(onReady: ready),
          );
        }
        return const Center(child: CustomLoading());
      },
    ),
  );
}
