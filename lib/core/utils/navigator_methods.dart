import 'package:material_ui/material_ui.dart';

import '../custom_widgets/custom_loading.dart';

abstract final class NavigatorMethods {
  static final key = GlobalKey<NavigatorState>();
  static Future<T?> pushNamed<T extends Object?>(
    String name, {
    Object? arguments,
  }) => key.currentState!.pushNamed<T>(name, arguments: arguments);
  static Future<T?> pushReplacementNamed<T extends Object?>(
    String name, {
    Object? arguments,
  }) => key.currentState!.pushReplacementNamed<T, Object?>(
    name,
    arguments: arguments,
  );
  static Future<T?> pushNamedAndRemoveUntil<T extends Object?>(String name) =>
      key.currentState!.pushNamedAndRemoveUntil<T>(name, (_) => false);
  static void returnTo(String name) =>
      key.currentState!.popUntil((r) => r.settings.name == name || r.isFirst);
  static void back<T extends Object?>([T? value]) =>
      key.currentState!.pop<T>(value);
  static OverlayEntry? _overlay;
  static int _pending = 0;
  static void loading() {
    final overlay = key.currentState?.overlay;
    if (overlay == null) return;
    _pending++;
    if (_overlay != null) return;
    _overlay = OverlayEntry(
      builder: (c) => Stack(
        children: [
          ModalBarrier(
            dismissible: false,
            color: Theme.of(c).colorScheme.scrim.withValues(alpha: .30),
          ),
          const Center(child: CustomLoading()),
        ],
      ),
    );
    overlay.insert(_overlay!);
  }

  static void loadingOff() {
    if (_pending > 0) _pending--;
    if (_pending == 0) {
      _overlay?.remove();
      _overlay = null;
    }
  }

  static Future<T> whileLoading<T>(Future<T> Function() action) async {
    loading();
    try {
      return await action();
    } finally {
      loadingOff();
    }
  }
}
