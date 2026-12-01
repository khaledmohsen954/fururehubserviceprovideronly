import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../locale/app_locale_key.dart';

class CustomLoading extends StatelessWidget {
  const CustomLoading({super.key});

  @override
  Widget build(BuildContext context) => CircularProgressIndicator.adaptive(
    semanticsLabel: AppLocaleKey.loading.tr(),
  );
}
