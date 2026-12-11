import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/animations/state_switcher_widget.dart';
import '../../../../core/app/app_spaces.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/widgets/custom_state_widget.dart';
import '../../../../core/widgets/fade_slide_in_widget.dart';
import '../cubit/my_teams_cubit.dart';
import '../cubit/my_teams_state.dart';
import 'my_team_card_widget.dart';
import 'my_teams_skeleton_widget.dart';
import '../../../../core/animations/ball_refresh_indicator.dart';
import '../../../notifications/data/models/notification_model.dart';
import '../../../notifications/presentation/cubit/notifications_cubit.dart';
import '../../../notifications/presentation/cubit/notifications_state.dart';
import 'team_invitation_attention_card_widget.dart';

class MyTeamsBlocBuilder extends StatelessWidget {
  const MyTeamsBlocBuilder({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MyTeamsCubit, MyTeamsState>(
      builder: (context, state) {
        return BlocBuilder<NotificationsCubit, NotificationsState>(
          builder: (context, notificationState) {
            final invitation = _pendingInvitation(notificationState);
            return StateSwitcherWidget(
              stateKey: state.runtimeType,
              child: switch (state) {
                MyTeamsSuccess(:final teams)
                    when teams.isEmpty && invitation == null =>
                  CustomStateWidget(
                    title: 'teams.list.empty_title'.tr(context: context),
                    description: 'teams.list.empty_desc'.tr(context: context),
                    actionText: 'teams.list.new_team'.tr(context: context),
                    onActionTap: () =>
                        Navigator.of(context).pushNamed(AppRoutes.createTeam),
                  ),
                MyTeamsSuccess(:final teams) => BallRefreshIndicator(
                  onRefresh: () => context.read<MyTeamsCubit>().load(),
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    padding: EdgeInsets.fromLTRB(
                      16.r,
                      16.r,
                      16.r,
                      16.r + MediaQuery.paddingOf(context).bottom,
                    ),
                    itemCount: teams.length + (invitation == null ? 0 : 1),
                    separatorBuilder: (_, _) => hSpace(12),
                    itemBuilder: (_, index) {
                      if (invitation != null && index == 0) {
                        return FadeSlideInWidget(
                          child: TeamInvitationAttentionCardWidget(
                            notification: invitation,
                          ),
                        );
                      }
                      final teamIndex = index - (invitation == null ? 0 : 1);
                      return FadeSlideInWidget(
                        index: index,
                        child: MyTeamCardWidget(team: teams[teamIndex]),
                      );
                    },
                  ),
                ),
                MyTeamsError(:final message) => CustomStateWidget(
                  title: message.tr(context: context),
                  description: '',
                  actionText: 'common.retry'.tr(context: context),
                  onActionTap: () => context.read<MyTeamsCubit>().load(),
                ),
                _ => const MyTeamsSkeletonWidget(),
              },
            );
          },
        );
      },
    );
  }

  NotificationModel? _pendingInvitation(NotificationsState state) {
    if (state is! NotificationsSuccess) return null;
    for (final notification in state.items) {
      if (!notification.isRead &&
          notification.type ==
              TeamInvitationAttentionCardWidget.invitationType &&
          notification.data['teamName']?.trim().isNotEmpty == true &&
          notification.data['inviteCode']?.trim().isNotEmpty == true) {
        return notification;
      }
    }
    return null;
  }
}
