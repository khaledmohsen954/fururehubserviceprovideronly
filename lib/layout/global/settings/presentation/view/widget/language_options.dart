import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:futurehube/core/locale/app_locales.dart';
import 'package:futurehube/core/theme/app_container_decoration.dart';
import 'package:futurehube/core/theme/app_text_style.dart';
import 'package:futurehube/core/utils/app_images.dart';
import 'package:futurehube/core/utils/feedback_methods.dart';
import 'package:futurehube/core/utils/navigator_methods.dart';
import 'package:material_ui/material_ui.dart';

import '../../cubit/language_cubit.dart';

class LanguageOptions extends StatelessWidget {
  const LanguageOptions({super.key});

  @override
  Widget build(BuildContext c) => BlocConsumer<LanguageCubit, LanguageState>(
    listener: (context, state) {
      final failure = state.setting.error;
      if (failure != null) {
        FeedbackMethods.toast(failure.errMessage.tr(), type: ToastType.error);
      }
    },
    builder: (context, state) => ListView(
      padding: EdgeInsetsDirectional.all(20.r),
      children: [
        for (final locale in AppLocales.supported)
          Padding(
            padding: EdgeInsetsDirectional.only(bottom: 8.h),
            child: Ink(
              decoration: appContainerDecoration(context),
              child: ListTile(
                leading: Image.asset(
                  switch (locale.languageCode) {
                    'ar' => AppImages.flagAr,
                    'ur' => AppImages.flagUr,
                    _ => AppImages.flagEn,
                  },
                  width: 28.r,
                  height: 24.r,
                ),
                title: Text(
                  AppLocales.names[locale]!.tr(),
                  style: AppTextStyle.textD16B(context),
                ),
                selected: context.locale == locale,
                trailing: Icon(
                  context.locale == locale
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                ),
                onTap: state.setting.isLoading
                    ? null
                    : () => context.read<LanguageCubit>().change(
                        locale,
                        context.setLocale,
                        onSuccess: () {
                          if (context.mounted) NavigatorMethods.back();
                        },
                      ),
              ),
            ),
          ),
      ],
    ),
  );
}
