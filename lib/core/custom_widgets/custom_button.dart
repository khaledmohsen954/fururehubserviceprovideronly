import 'package:material_ui/material_ui.dart';

import '../network/status_state.dart';
import '../theme/app_text_style.dart';
import 'custom_loading.dart';

class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.cubitState,
  });
  final String label;
  final VoidCallback? onPressed;
  final StatusState<dynamic>? cubitState;

  @override
  Widget build(BuildContext c) {
    final busy = cubitState?.isLoading ?? false;
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: busy ? null : onPressed,
        child: busy
            ? const CustomLoading()
            : Text(
                label,
                style: AppTextStyle.buttonStyle(c),
                textAlign: TextAlign.center,
              ),
      ),
    );
  }
}
