import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/extensions/app_display_extensions.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/utils/media_url.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/initials_avatar_widget.dart';
import '../../data/models/pending_team_invitation_model.dart';

class PendingTeamInvitationRowWidget extends StatelessWidget {
  const PendingTeamInvitationRowWidget({
    required this.invitation,
    required this.cancelling,
    required this.isLast,
    required this.onCancel,
    super.key,
  });

  final PendingTeamInvitationModel invitation;
  final bool cancelling;
  final bool isLast;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final name =
        invitation.invitedPlayerName ??
        'teams.invite.pending_player'.tr(context: context);
    final avatarUrl = MediaUrl.resolve(invitation.invitedPlayerAvatarUrl);
    final until = DateFormat.yMd(
      context.locale.languageCode,
    ).format(invitation.expiresAtUtc.toLocal());

    return Container(
      constraints: BoxConstraints(minHeight: 86.h),
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: AppColors.lightSurface)),
      ),
      child: Row(
        children: [
          CustomButton(
            text: 'teams.invite.cancel'.tr(context: context),
            type: CustomButtonType.outline,
            width: 72.w,
            height: 42.h,
            borderRadius: 12,
            isLoading: cancelling,
            backgroundColor: AppColors.white,
            borderColor: AppColors.borderInput,
            textStyle: AppTextStyles.font13SemiBold.copyWith(
              color: AppColors.brandNavy,
            ),
            onTap: onCancel,
          ),
          vSpace(12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.font15Bold,
                ),
                hSpace(4),
                Text(
                  'teams.invite.pending_until'.tr(
                    context: context,
                    namedArgs: {'date': until},
                  ),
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
          if (avatarUrl == null)
            InitialsAvatarWidget(
              initials: name.initials,
              color: AppColors.white,
              size: 42,
              textStyle: AppTextStyles.font13Bold.copyWith(
                color: AppColors.textSecondary,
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
        ],
      ),
    );
  }
}
