import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:futurehube/core/custom_widgets/custom_button.dart';
import 'package:futurehube/core/custom_widgets/custom_form_field.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:futurehube/core/routes/routes_name.dart';
import 'package:futurehube/core/theme/app_text_style.dart';
import 'package:futurehube/core/utils/feedback_methods.dart';
import 'package:futurehube/core/utils/navigator_methods.dart';
import 'package:futurehube/core/utils/validators.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../cubit/auth_cubit.dart';

class CredentialsSection extends StatefulWidget {
  const CredentialsSection({super.key});

  @override
  State<CredentialsSection> createState() => _CredentialsState();
}

class _CredentialsState extends State<CredentialsSection> {
  final mobile = TextEditingController(), password = TextEditingController();
  final form = GlobalKey<FormState>();
  bool passwordStep = false;
  String? account;

  @override
  void dispose() {
    mobile.dispose();
    password.dispose();
    super.dispose();
  }

  void entered() {
    password.clear();
    NavigatorMethods.pushNamedAndRemoveUntil(RoutesName.account);
  }

  void submit(AuthCubit cubit) {
    if (!form.currentState!.validate()) return;
    if (!passwordStep) {
      setState(() => passwordStep = true);
      return;
    }
    cubit.login(
      Validators.digits(mobile.text),
      password.text,
      puncherId: account,
      onReady: entered,
    );
  }

  @override
  Widget build(BuildContext c) => BlocConsumer<AuthCubit, AuthState>(
    listener: (c, state) {
      final e = state.login.error;
      if (e != null) {
        FeedbackMethods.errorDialog(
          c,
          e.serverText ? e.errMessage : e.errMessage.tr(),
        );
      }
    },
    builder: (c, state) => Form(
      key: form,
      child: ListView(
        padding: EdgeInsetsDirectional.all(24.r),
        children: [
          Text(AppLocaleKey.welcomeBack.tr(), style: AppTextStyle.headline(c)),
          Gap(8.h),
          Text(
            (passwordStep
                    ? AppLocaleKey.enterPassword
                    : AppLocaleKey.enterMobile)
                .tr(),
            style: AppTextStyle.textG14R(c),
          ),
          Gap(18.h),
          if (!passwordStep)
            CustomFormField(
              label: AppLocaleKey.mobile.tr(),
              controller: mobile,
              keyboardType: TextInputType.phone,
              autofillHints: const [AutofillHints.telephoneNumber],
              validator: (v) => Validators.saudiMobile(v ?? '')
                  ? null
                  : AppLocaleKey.invalidMobile.tr(),
            )
          else ...[
            TextButton(
              onPressed: state.login.isLoading
                  ? null
                  : () {
                      password.clear();
                      setState(() {
                        passwordStep = false;
                        account = null;
                      });
                    },
              child: Text(mobile.text),
            ),
            CustomFormField(
              label: AppLocaleKey.password.tr(),
              controller: password,
              obscureText: true,
              autofillHints: const [AutofillHints.password],
              validator: (v) => v == null || v.isEmpty
                  ? AppLocaleKey.enterPassword.tr()
                  : null,
            ),
          ],
          TextButton(
            onPressed: state.login.isLoading
                ? null
                : () => NavigatorMethods.pushNamed(
                    passwordStep ? RoutesName.recover : RoutesName.activate,
                    arguments: mobile.text,
                  ),
            child: Text(
              (passwordStep
                      ? AppLocaleKey.forgotPassword
                      : AppLocaleKey.firstAccess)
                  .tr(),
            ),
          ),
          if (state.accounts.isNotEmpty && passwordStep) ...[
            Gap(12.h),
            Text(
              AppLocaleKey.chooseAccount.tr(),
              style: AppTextStyle.textD16B(c),
            ),
            for (final a in state.accounts)
              ListTile(
                title: Text(a.name),
                trailing: Icon(
                  a.id == account
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                ),
                onTap: () => setState(() => account = a.id),
              ),
          ],
          Gap(24.h),
          if (state.session.error case final failure?) ...[
            Text(
              failure.serverText ? failure.errMessage : failure.errMessage.tr(),
              style: AppTextStyle.textG14R(c),
            ),
            CustomButton(
              label: AppLocaleKey.retry.tr(),
              onPressed: () => c.read<AuthCubit>().loadAfterLogin(entered),
              cubitState: state.login,
            ),
          ] else
            CustomButton(
              label: (passwordStep ? AppLocaleKey.signIn : AppLocaleKey.next)
                  .tr(),
              onPressed: state.accounts.isNotEmpty && account == null
                  ? null
                  : () => submit(c.read<AuthCubit>()),
              cubitState: state.login,
            ),
        ],
      ),
    ),
  );
}
