import 'package:material_ui/material_ui.dart';

import '../theme/app_text_style.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppBar(
    BuildContext context, {
    super.key,
    required this.titleText,
    this.actions,
  });
  final String titleText;
  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext c) => AppBar(
    title: Text(titleText, style: AppTextStyle.textD16B(c)),
    actions: actions,
  );
}
