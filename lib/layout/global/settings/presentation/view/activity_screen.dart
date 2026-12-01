import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:futurehube/core/custom_widgets/design_preview_note.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:futurehube/core/theme/app_color.dart';
import 'package:futurehube/core/theme/app_text_style.dart';
import 'package:futurehube/core/utils/app_images.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import 'widget/member_page.dart';

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key, required this.points});
  final bool points;
  @override
  State<ActivityScreen> createState() => _ActivityState();
}

class _ActivityState extends State<ActivityScreen> {
  bool sample = false;
  final read = <int>{};
  @override
  Widget build(BuildContext c) => MemberPage(
    titleKey: widget.points ? AppLocaleKey.points : AppLocaleKey.notifications,
    index: widget.points ? 2 : 0,
    actions: [
      PopupMenuButton<bool>(
        tooltip: AppLocaleKey.sampleData.tr(),
        onSelected: (v) => setState(() => sample = v),
        itemBuilder: (_) => [
          PopupMenuItem(
            value: !sample,
            child: Text(
              (sample ? AppLocaleKey.showEmpty : AppLocaleKey.sampleData).tr(),
            ),
          ),
        ],
      ),
    ],
    body: ListView(
      padding: EdgeInsets.fromLTRB(24.w, 12.h, 24.w, 24.h),
      children: [
        Text(
          (sample ? AppLocaleKey.sampleLabel : AppLocaleKey.dataPending).tr(),
          style: AppTextStyle.textG14R(c),
        ),
        if (widget.points) ...[
          PointsCard(sample: sample),
          Gap(14.h),
          ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
            tileColor: AppColor.card(c),
            leading: const Icon(Icons.location_on_outlined),
            title: Text(AppLocaleKey.partners.tr()),
            subtitle: Text(AppLocaleKey.partnerHint.tr()),
            onTap: () => showModalBottomSheet<void>(
              context: c,
              showDragHandle: true,
              builder: (_) => SafeArea(
                child: Padding(
                  padding: EdgeInsets.all(24.r),
                  child: Text(AppLocaleKey.localOnly.tr()),
                ),
              ),
            ),
          ),
          Gap(18.h),
          Text(AppLocaleKey.redemptions.tr(), style: AppTextStyle.textD16B(c)),
        ],
        if (!sample) ...[
          Gap(widget.points ? 34.h : 110.h),
          Image.asset(
            widget.points
                ? AppImages.rewardFolder
                : AppImages.notificationsEmpty,
            height: 150.r,
          ),
          Gap(12.h),
          Text(
            (widget.points ? AppLocaleKey.noRedemptions : AppLocaleKey.noAlerts)
                .tr(),
            style: AppTextStyle.textD16B(c),
            textAlign: TextAlign.center,
          ),
          if (!widget.points)
            Text(AppLocaleKey.alertsHint.tr(), textAlign: TextAlign.center),
        ],
        if (sample && widget.points)
          for (final (label, asset) in [
            (AppLocaleKey.carWash, AppImages.partnerWash),
            (AppLocaleKey.refuel, AppImages.partnerFuel),
            (AppLocaleKey.repair, AppImages.partnerRepair),
          ])
            ListTile(
              leading: Image.asset(asset, width: 42.r),
              title: Text(label.tr()),
              subtitle: Text(AppLocaleKey.sampleDate.tr()),
              trailing: Text(AppLocaleKey.pointsUnit.tr(args: ['+20'])),
            ),
        if (sample && !widget.points)
          for (int i = 0; i < 3; i++)
            Card(
              color: read.contains(i)
                  ? AppColor.background(c)
                  : AppColor.card(c),
              child: ListTile(
                leading: Image.asset(AppImages.trophy, width: 38.r),
                title: Text(
                  AppLocaleKey.alertTitle.tr(),
                  style: AppTextStyle.textD16B(c),
                ),
                subtitle: Text(
                  '${AppLocaleKey.alertBody.tr()}\n${AppLocaleKey.sampleDate.tr()}',
                ),
                onTap: () {
                  setState(() => read.add(i));
                  showModalBottomSheet<void>(
                    context: c,
                    showDragHandle: true,
                    builder: (_) => SafeArea(
                      child: Padding(
                        padding: EdgeInsets.all(24.r),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Image.asset(AppImages.trophy, height: 56.r),
                            Text(AppLocaleKey.alertTitle.tr()),
                            Text(AppLocaleKey.alertBody.tr()),
                            Text(AppLocaleKey.sampleLabel.tr()),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
      ],
    ),
  );
}

class PointsCard extends StatelessWidget {
  const PointsCard({super.key, required this.sample});
  final bool sample;
  @override
  Widget build(BuildContext c) => Container(
    padding: EdgeInsets.all(16.r),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: [AppColor.brand, Theme.of(c).colorScheme.secondary],
      ),
      borderRadius: BorderRadius.circular(14.r),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppLocaleKey.collected.tr(), style: AppTextStyle.onBrand(c)),
              Text(
                sample ? AppLocaleKey.pointsUnit.tr(args: ['1500']) : '—',
                style: AppTextStyle.inverseHeading(c),
              ),
            ],
          ),
        ),
        FilledButton.tonal(
          onPressed: () => DesignPreviewNote.explain(c),
          child: Text(AppLocaleKey.redeem.tr()),
        ),
      ],
    ),
  );
}
