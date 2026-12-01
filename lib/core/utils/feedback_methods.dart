import 'package:material_ui/material_ui.dart';
import 'package:easy_localization/easy_localization.dart';

import '../locale/app_locale_key.dart';
import '../theme/app_color.dart';
import 'navigator_methods.dart';

enum ToastType { success, error, warning, info }

abstract final class FeedbackMethods {
  static final messenger = GlobalKey<ScaffoldMessengerState>();
  static void toast(String message, {ToastType type = ToastType.info}) {
    final c = messenger.currentContext;
    if (c == null) return;
    final icon = switch (type) {
      ToastType.success => Icons.check_circle_outline,
      ToastType.error => Icons.error_outline,
      ToastType.warning => Icons.warning_amber,
      ToastType.info => Icons.info_outline,
    };
    messenger.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: type == ToastType.error
              ? AppColor.error(c)
              : AppColor.mainColor(c),
          content: Row(
            children: [
              Icon(icon, color: AppColor.background(c)),
              Expanded(child: Text(message)),
            ],
          ),
        ),
      );
  }

  static Future<void> errorDialog(BuildContext c, String text) =>
      showDialog<void>(
        context: c,
        builder: (context) => AlertDialog(
          content: Text(text),
          actions: [
            TextButton(
              onPressed: NavigatorMethods.back,
              child: Text(AppLocaleKey.close.tr()),
            ),
          ],
        ),
      );
}
