import 'package:material_ui/material_ui.dart';

abstract final class AppColor {
  static const outcomeGreen = Color(0xff008000), outcomeRed = Color(0xffDC3434);
  static const avatarBackdrop = Color(0xFFBDD6FF);
  static const brand = Color(0xFF54217E),
      ink = Color(0xFF15131A),
      muted = Color(0xFF666666),
      accent = Color(0xFF93DF80),
      panel = Color(0xFFF6F7FB),
      light = Color(0xFFFFFFFF),
      danger = Color(0xFFB3261E);
  static Color mainColor(BuildContext c) => Theme.of(c).colorScheme.primary;
  static Color greyColor(BuildContext c) =>
      Theme.of(c).colorScheme.onSurfaceVariant;
  static Color textColor(BuildContext c) => Theme.of(c).colorScheme.onSurface;
  static Color background(BuildContext c) => Theme.of(c).colorScheme.surface;
  static Color card(BuildContext c) =>
      Theme.of(c).colorScheme.surfaceContainerLow;
  static Color highlight(BuildContext c) => Theme.of(c).colorScheme.tertiary;
  static Color error(BuildContext c) => Theme.of(c).colorScheme.error;
}
