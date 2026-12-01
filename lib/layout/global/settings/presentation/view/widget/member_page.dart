import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:futurehube/core/theme/app_text_style.dart';
import 'package:futurehube/core/utils/app_images.dart';
import 'package:futurehube/core/utils/navigator_methods.dart';
import 'package:futurehube/layout/service_provider/service_provider_bottom_nav/presentation/view/provider_shell.dart';
import 'package:futurehube/layout/service_provider/service_provider_bottom_nav/presentation/view/widget/provider_nav_bar.dart';
import 'package:material_ui/material_ui.dart';

class MemberPage extends StatelessWidget {
  const MemberPage({
    super.key,
    required this.titleKey,
    required this.body,
    this.index = 3,
    this.actions = const [],
  });
  final String titleKey;
  final Widget body;
  final int index;
  final List<Widget> actions;
  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(
      centerTitle: true,
      leading: IconButton(
        icon: const BackButtonIcon(),
        onPressed: NavigatorMethods.back,
        tooltip: AppLocaleKey.back.tr(),
      ),
      title: Text(titleKey.tr(), style: AppTextStyle.textD16B(c)),
      actions: [
        ...actions,
        Padding(
          padding: EdgeInsetsDirectional.only(end: 20.w, start: 6.w),
          child: Image.asset(AppImages.mark, width: 20.r),
        ),
      ],
    ),
    body: SafeArea(top: false, child: body),
    bottomNavigationBar: ProviderShell.shellKey.currentContext == null
        ? null
        : ProviderNavBar(index: index, onTab: ProviderShell.returnToTab),
  );
}
