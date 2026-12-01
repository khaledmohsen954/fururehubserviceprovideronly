import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:futurehube/core/theme/app_color.dart';
import 'package:futurehube/core/utils/app_images.dart';
import 'package:material_ui/material_ui.dart';

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    this.url,
    this.localPath,
    required this.onEdit,
  });
  final String? url, localPath;
  final VoidCallback onEdit;
  @override
  Widget build(BuildContext c) {
    final fallback = ColoredBox(
      color: AppColor.avatarBackdrop,
      child: Image.asset(AppImages.avatar, fit: BoxFit.cover),
    );
    final valid = Uri.tryParse(url ?? '')?.scheme == 'https';
    return Semantics(
      button: true,
      label: AppLocaleKey.profilePhoto.tr(),
      child: InkWell(
        onTap: onEdit,
        customBorder: const CircleBorder(),
        child: SizedBox.square(
          dimension: 100.r,
          child: Stack(
            children: [
              Positioned.fill(
                child: ClipOval(
                  child: localPath != null
                      ? Image.file(File(localPath!), fit: BoxFit.cover)
                      : valid
                      ? CachedNetworkImage(
                          imageUrl: url!,
                          fit: BoxFit.cover,
                          errorWidget: (_, _, _) => fallback,
                        )
                      : fallback,
                ),
              ),
              PositionedDirectional(
                bottom: 0,
                end: 8.r,
                child: CircleAvatar(
                  radius: 13.r,
                  backgroundColor: AppColor.accent,
                  child: SvgPicture.asset(AppImages.edit, width: 15.r),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
