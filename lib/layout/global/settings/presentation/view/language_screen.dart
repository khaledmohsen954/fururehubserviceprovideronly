import 'package:easy_localization/easy_localization.dart';
import 'package:futurehube/core/custom_widgets/custom_app_bar.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:material_ui/material_ui.dart';

import 'widget/language_options.dart';

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: CustomAppBar(context, titleText: AppLocaleKey.selectLanguage.tr()),
    body: const SafeArea(child: LanguageOptions()),
  );
}
