import 'package:easy_localization/easy_localization.dart';
import 'package:futurehube/core/custom_widgets/custom_app_bar.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:material_ui/material_ui.dart';

import 'widget/code_reader.dart';

class ScanScreen extends StatelessWidget {
  const ScanScreen({super.key});
  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: CustomAppBar(c, titleText: AppLocaleKey.scan.tr()),
    body: const SafeArea(child: CodeReader()),
  );
}
