import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_shadows.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/app_top_snack_bar.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/initials_avatar_widget.dart';
import '../../../notifications/data/models/notification_model.dart';
import '../../../notifications/presentation/cubit/notifications_cubit.dart';
import '../../../notifications/presentation/cubit/unread_notifications_cubit.dart';
import '../cubit/join_team_cubit.dart';
import '../cubit/join_team_state.dart';
import '../cubit/my_teams_cubit.dart';
import '../../../../core/styles/app_icons.dart';

/// A prominent, actionable invitation card shown above the player's teams.
///
/// Team invitations are delivered as notifications. The server includes the
/// team name and invite code in the notification data so the card can accept
/// the invitation without asking the player to copy a code manually.
class TeamInvitationAttentionCardWidget extends StatelessWidget {
  const TeamInvitationAttentionCardWidget({
    required this.notification,
    super.key,
  });

  static const invitationType = 'team.invitation_received';

  final NotificationModel notification;

  @override
  Widget build(BuildContext context) {
    final teamName = notification.data['teamName']?.trim();
    final inviteCode = notification.data['inviteCode']?.trim();
    if (teamName == null ||
        teamName.isEmpty ||
        inviteCode == null ||
        inviteCode.isEmpty) {
      return const SizedBox.shrink();
    }

    final initials = _initials(teamName);
    return BlocConsumer<JoinTeamCubit, JoinTeamState>(
      listener: (context, state) {
        switch (state) {
          case JoinTeamSuccess(:final team):
            context.read<NotificationsCubit>().markRead(notification.id);
            context.read<UnreadNotificationsCubit>().refresh();
            context.read<MyTeamsCubit>().load();
            AppTopSnackBar.showSuccess(
              context,
              'teams.list.invitation_joined'.tr(
                context: context,
                args: [team.name],
              ),
            );
          case JoinTeamError(:final message):
            AppTopSnackBar.showError(context, message.tr(context: context));
          default:
            break;
        }
      },
      builder: (context, state) {
        final isJoining = state is JoinTeamLoading;
        return Container(
          padding: EdgeInsets.all(12.r),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(color: AppColors.accentGold, width: 1.3),
            boxShadow: AppShadows.card,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InitialsAvatarWidget(
                    initials: initials,
                    color: AppColors.successGreen,
                    size: 38,
                    textStyle: AppTextStyles.font14Bold,
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              AppIcons.notificationsActiveRounded,
                              color: AppColors.accentGold,
                              size: 16.r,
                            ),
                            SizedBox(width: 4.w),
                            Expanded(
                              child: Text(
                                'teams.list.invitation_badge'.tr(
                                  context: context,
                                ),
                                style: AppTextStyles.font12Bold.copyWith(
                                  color: AppColors.goldDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 3.h),
                        Text(
                          notification.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.font14Bold.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          teamName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.font12Regular.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: CustomButton(
                      text: 'teams.list.invitation_join'.tr(context: context),
                      type: CustomButtonType.secondary,
                      height: 44.h,
                      borderRadius: 12,
                      isLoading: isJoining,
                      textStyle: AppTextStyles.font13Bold.copyWith(
                        color: AppColors.white,
                      ),
                      onTap: () =>
                          context.read<JoinTeamCubit>().join(inviteCode),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    flex: 2,
                    child: CustomButton(
                      text: 'teams.list.invitation_dismiss'.tr(
                        context: context,
                      ),
                      type: CustomButtonType.outline,
                      height: 44.h,
                      borderRadius: 12,
                      textStyle: AppTextStyles.font13SemiBold.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      onTap: () {
                        context.read<NotificationsCubit>().markRead(
                          notification.id,
                        );
                        context.read<UnreadNotificationsCubit>().refresh();
                        AppTopSnackBar.showInfo(
                          context,
                          'teams.list.invitation_dismissed'.tr(
                            context: context,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  static String _initials(String value) {
    final words = value
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList();
    if (words.isEmpty) return '?';
    if (words.length == 1) return words.first.characters.first.toUpperCase();
    return '${words.first.characters.first}${words.last.characters.first}'
        .toUpperCase();
  }
}
