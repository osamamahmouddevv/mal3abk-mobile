import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/extensions/app_display_extensions.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_shadows.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/utils/media_url.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/initials_avatar_widget.dart';
import '../../../profile/data/models/player_search_result_model.dart';

class PlayerInviteRowWidget extends StatelessWidget {
  const PlayerInviteRowWidget({
    required this.player,
    required this.sent,
    required this.sending,
    required this.isLast,
    required this.onInvite,
    super.key,
  });

  final PlayerSearchResultModel player;
  final bool sent;
  final bool sending;
  final bool isLast;
  final VoidCallback onInvite;

  @override
  Widget build(BuildContext context) {
    final avatarUrl = MediaUrl.resolve(player.avatarUrl);
    final name = player.fullName;
    final city =
        player.city ?? 'teams.invite.player_city_unknown'.tr(context: context);

    return Container(
      constraints: BoxConstraints(minHeight: 92.h),
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: AppColors.lightSurface)),
      ),
      child: Row(
        children: [
          if (avatarUrl == null)
            InitialsAvatarWidget(
              initials: name.initials,
              color: AppColors.lightSurface,
              size: 42,
              textStyle: AppTextStyles.font14Bold.copyWith(
                color: AppColors.brandNavy,
              ),
            )
          else
            ClipOval(
              child: CachedNetworkImage(
                imageUrl: avatarUrl,
                width: 42.r,
                height: 42.r,
                fit: BoxFit.cover,
                placeholder: (_, _) => InitialsAvatarWidget(
                  initials: name.initials,
                  color: AppColors.lightSurface,
                  size: 42,
                ),
                errorWidget: (_, _, _) => InitialsAvatarWidget(
                  initials: name.initials,
                  color: AppColors.lightSurface,
                  size: 42,
                ),
              ),
            ),
          vSpace(12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.font15Bold,
                ),
                hSpace(4),
                Text(
                  city,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.font12Regular.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          vSpace(12),
          if (sent)
            Container(
              width: 110.w,
              height: 48.h,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.successLight,
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(color: AppColors.successBorder),
              ),
              child: Text(
                'teams.invite.sent'.tr(context: context),
                style: AppTextStyles.font13SemiBold.copyWith(
                  color: AppColors.successText,
                ),
              ),
            )
          else
            CustomButton(
              text: 'teams.invite.send'.tr(context: context),
              width: 110.w,
              height: 48.h,
              borderRadius: 14,
              isLoading: sending,
              boxShadow: AppShadows.redGlow,
              textStyle: AppTextStyles.font14Bold.copyWith(
                color: AppColors.white,
              ),
              onTap: onInvite,
            ),
        ],
      ),
    );
  }
}
