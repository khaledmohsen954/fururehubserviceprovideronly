import 'package:flutter/widgets.dart';

import '../locale/app_locales.dart';

extension AppContext on BuildContext {
  double get width => MediaQuery.sizeOf(this).width;
  double get height => MediaQuery.sizeOf(this).height;
  bool isRTL() => Directionality.of(this) == TextDirection.rtl;
  String? get fontFamily =>
      Localizations.localeOf(this) == AppLocales.english ? null : 'Cairo';
}
