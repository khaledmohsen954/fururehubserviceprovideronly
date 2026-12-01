import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:futurehube/core/custom_widgets/custom_app_bar.dart';
import 'package:futurehube/core/custom_widgets/custom_button.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:futurehube/core/routes/routes_name.dart';
import 'package:futurehube/core/utils/feedback_methods.dart';
import 'package:futurehube/core/utils/navigator_methods.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/model/auth_model.dart';
import '../cubit/auth_cubit.dart';
import 'widget/profile_summary.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key, required this.profile});
  final ProviderProfile profile;

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: CustomAppBar(c, titleText: AppLocaleKey.profile.tr()),
    body: SafeArea(
      child: ListView(
        padding: EdgeInsetsDirectional.all(24.r),
        children: [
          ProfileSummary(profile: profile),
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(AppLocaleKey.language.tr()),
            onTap: () => NavigatorMethods.pushNamed(RoutesName.language),
          ),
        ],
      ),
    ),
    bottomNavigationBar: SafeArea(
      child: Padding(
        padding: EdgeInsetsDirectional.all(20.r),
        child: BlocConsumer<AuthCubit, AuthState>(
          listener: (context, state) {
            final failure = state.exiting.error;
            if (failure != null) {
              FeedbackMethods.errorDialog(
                context,
                failure.serverText
                    ? failure.errMessage
                    : failure.errMessage.tr(),
              );
            }
          },
          builder: (c, state) => CustomButton(
            label: AppLocaleKey.signOut.tr(),
            cubitState: state.exiting,
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: c,
                builder: (d) => AlertDialog(
                  title: Text(AppLocaleKey.confirmSignOut.tr()),
                  actions: [
                    TextButton(
                      onPressed: () => NavigatorMethods.back(false),
                      child: Text(AppLocaleKey.back.tr()),
                    ),
                    FilledButton(
                      onPressed: () => NavigatorMethods.back(true),
                      child: Text(AppLocaleKey.signOut.tr()),
                    ),
                  ],
                ),
              );
              if (ok == true && c.mounted) {
                await c.read<AuthCubit>().logout(
                  () => NavigatorMethods.pushNamedAndRemoveUntil(
                    RoutesName.login,
                  ),
                );
              }
            },
          ),
        ),
      ),
    ),
  );
}
