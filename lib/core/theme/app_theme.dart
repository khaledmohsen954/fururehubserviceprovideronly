import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'app_color.dart';
import '../locale/app_locales.dart';

abstract final class AppTheme {
  static ThemeData light(Locale locale) {
    final scheme = ColorScheme.fromSeed(seedColor: AppColor.brand).copyWith(
      primary: AppColor.brand,
      onPrimary: AppColor.light,
      surface: AppColor.light,
      onSurface: AppColor.ink,
      onSurfaceVariant: AppColor.muted,
      surfaceContainerLow: AppColor.panel,
      tertiary: AppColor.accent,
      error: AppColor.danger,
    );
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      fontFamily: locale == AppLocales.english ? null : 'Cairo',
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        surfaceTintColor: scheme.surface,
        centerTitle: true,
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: Size(0, 50.h.clamp(48.0, 64.0)),
          shape: const StadiumBorder(),
        ),
      ),
    );
  }
}
