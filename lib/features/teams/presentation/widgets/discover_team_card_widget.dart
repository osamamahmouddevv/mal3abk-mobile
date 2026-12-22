import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/extensions/app_display_extensions.dart';
import '../../../../core/extensions/place_name_extension.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_shadows.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/app_badge_widget.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/initials_avatar_widget.dart';
import '../../../../core/widgets/press_scale_widget.dart';
import '../../../matches/presentation/models/team_challenge_opponent.dart';
import '../../data/models/team_discovery_model.dart';

class DiscoverTeamCardWidget extends StatelessWidget {
  const DiscoverTeamCardWidget({
    required this.team,
    required this.isMyTeam,
    super.key,
  });

  final TeamDiscoveryModel team;
  final bool isMyTeam;

  @override
  Widget build(BuildContext context) {
    final lang = context.locale.languageCode;
    final avatarColor = team.teamColor == null
        ? AppColors.teamAvatarPalette[team.id.runes.fold<int>(
                0,
                (sum, rune) => sum + rune,
              ) %
              AppColors.teamAvatarPalette.length]
        : AppColors.teamColorFromHex(team.teamColor);
    final initials = team.name.initials;
    final fallbackAvatar = InitialsAvatarWidget(
      initials: initials,
      color: avatarColor,
      size: 46,
    );
    final logoUrl = team.logoUrl?.trim();
    final avatar = logoUrl == null || logoUrl.isEmpty
        ? fallbackAvatar
        : ClipOval(
            child: CachedNetworkImage(
              imageUrl: logoUrl,
              width: 46.r,
              height: 46.r,
              fit: BoxFit.cover,
              placeholder: (_, _) => fallbackAvatar,
              errorWidget: (_, _, _) => fallbackAvatar,
            ),
          );

    return PressScaleWidget(
      child: GestureDetector(
        onTap: () => Navigator.of(
          context,
        ).pushNamed(AppRoutes.teamProfile, arguments: team.id),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 11.h),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(color: AppColors.borderCard),
            boxShadow: AppShadows.card,
          ),
          child: Row(
            children: [
              avatar,
              vSpace(10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      team.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.font14Bold,
                    ),
                    hSpace(3),
                    Text(
                      'teams.common.meta_members'.tr(
                        context: context,
                        args: [
                          context.placeName(
                            city: team.city,
                            area: team.district,
                          ),
                          team.memberCount.toLocalizedDigits(lang),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.font11Regular,
                    ),
                    hSpace(5),
                    Wrap(
                      spacing: 5.w,
                      runSpacing: 4.h,
                      children: [
                        if (team.isRecruiting)
                          AppBadgeWidget(
                            text: 'teams.list.recruiting'.tr(context: context),
                            type: AppBadgeType.success,
                          ),
                        if (team.canBeChallenged)
                          AppBadgeWidget(
                            text: 'teams.list.open_challenges'.tr(
                              context: context,
                            ),
                            type: AppBadgeType.warning,
                          ),
                      ],
                    ),
                    hSpace(6),
                    if (team.lastFiveResults.isEmpty)
                      Text(
                        'teams.list.not_played_yet'.tr(context: context),
                        style: AppTextStyles.font10Regular.copyWith(
                          color: AppColors.textMuted,
                        ),
                      )
                    else
                      Row(
                        children: [
                          Text(
                            'teams.list.last_five'.tr(context: context),
                            style: AppTextStyles.font10Regular.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          vSpace(5),
                          ...team.lastFiveResults.take(5).map((result) {
                            final normalizedResult = result.toLowerCase();
                            final (
                              shortKey,
                              labelKey,
                              color,
                              background,
                            ) = switch (normalizedResult) {
                              'win' => (
                                'teams.list.result_win_short',
                                'teams.list.result_win',
                                AppColors.successGreen,
                                AppColors.successLight,
                              ),
                              'draw' => (
                                'teams.list.result_draw_short',
                                'teams.list.result_draw',
                                AppColors.goldDark,
                                AppColors.goldLight,
                              ),
                              'loss' => (
                                'teams.list.result_loss_short',
                                'teams.list.result_loss',
                                AppColors.redDark,
                                AppColors.redLight,
                              ),
                              _ => (
                                'teams.list.result_unknown_short',
                                'teams.list.result_unknown',
                                AppColors.textSecondary,
                                AppColors.lightSurface,
                              ),
                            };
                            return Padding(
                              padding: EdgeInsetsDirectional.only(end: 3.w),
                              child: Tooltip(
                                message: labelKey.tr(context: context),
                                child: Container(
                                  width: 17.r,
                                  height: 17.r,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: background,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    shortKey.tr(context: context),
                                    style: AppTextStyles.font10Bold.copyWith(
                                      color: color,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                  ],
                ),
              ),
              vSpace(8),
              if (isMyTeam)
                AppBadgeWidget(
                  text: 'matches.challenge.my_team'.tr(context: context),
                  type: AppBadgeType.neutral,
                )
              else
                CustomButton(
                  text: 'teams.list.challenge_action'.tr(context: context),
                  type: CustomButtonType.outline,
                  width: 58.w,
                  height: 34.h,
                  borderRadius: 9,
                  backgroundColor: AppColors.white,
                  foregroundColor: team.canBeChallenged
                      ? AppColors.brandNavy
                      : AppColors.textMuted,
                  borderColor: team.canBeChallenged
                      ? AppColors.brandNavy
                      : AppColors.borderInput,
                  padding: EdgeInsets.zero,
                  textStyle: AppTextStyles.font11Bold,
                  enabled: team.canBeChallenged,
                  animateIn: false,
                  onTap: () => Navigator.of(context).pushNamed(
                    AppRoutes.challengeTeam,
                    arguments: TeamChallengeOpponent(
                      id: team.id,
                      name: team.name,
                      city: team.city,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
