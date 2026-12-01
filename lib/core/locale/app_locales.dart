import 'package:flutter/widgets.dart';

import 'app_locale_key.dart';

abstract final class AppLocales {
  static const arabic = Locale('ar'),
      english = Locale('en'),
      urdu = Locale('ur');
  static const supported = [arabic, english, urdu];
  static const directory = 'i18n';
  static final names = {
    arabic: AppLocaleKey.arabic,
    english: AppLocaleKey.english,
    urdu: AppLocaleKey.urdu,
  };
}
