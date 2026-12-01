import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../locale/app_locale_key.dart';
import '../theme/app_text_style.dart';
import '../utils/feedback_methods.dart';

class DesignPreviewNote extends StatelessWidget {
  const DesignPreviewNote({super.key});
  static Future<void> explain(BuildContext c) =>
      FeedbackMethods.errorDialog(c, AppLocaleKey.localOnly.tr());
  @override
  Widget build(BuildContext c) => Text(
    AppLocaleKey.previewHint.tr(),
    style: AppTextStyle.textG14R(c),
    textAlign: TextAlign.center,
  );
}
