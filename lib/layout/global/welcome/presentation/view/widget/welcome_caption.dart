import 'package:easy_localization/easy_localization.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:futurehube/core/theme/app_text_style.dart';
import 'package:material_ui/material_ui.dart';

class WelcomeCaption extends StatelessWidget {
  const WelcomeCaption({super.key});

  @override
  Widget build(BuildContext c) => Text.rich(
    TextSpan(
      text: AppLocaleKey.welcome.tr(),
      children: [
        const TextSpan(text: ' '),
        TextSpan(
          text: AppLocaleKey.welcomeAccent.tr(),
          style: AppTextStyle.accentHeadline(c),
        ),
      ],
    ),
    style: AppTextStyle.headline(c),
    textAlign: TextAlign.start,
  );
}
