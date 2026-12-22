import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/routes/routes.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../chat/presentation/cubit/chat_unread_cubit.dart';
import '../../../chat/presentation/screens/team_chat_screen.dart';
import '../cubit/home_team_activity_cubit.dart';
import '../cubit/home_team_activity_state.dart';
import '../../../../core/styles/app_icons.dart';

class HomeChatUnreadButtonWidget extends StatelessWidget {
  const HomeChatUnreadButtonWidget({super.key});

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<HomeTeamActivityCubit, HomeTeamActivityState>(
    builder: (context, activityState) =>
        BlocBuilder<ChatUnreadCubit, ChatUnreadState>(
          builder: (context, unreadState) {
            final summary = unreadState.summary;
            final primaryTeamId = activityState is HomeTeamActivitySuccess
                ? activityState.activity.firstTeamId
                : null;
            final unreadRoom = summary?.rooms
                .where((room) => room.unreadCount > 0)
                .firstOrNull;
            final unreadCount = summary == null
                ? 0
                : summary.totalMentions > 0
                ? summary.totalMentions
                : summary.totalUnread;

            return Padding(
              padding: EdgeInsetsDirectional.only(end: 8.w),
              child: Material(
                color: AppColors.lightGrayBackground,
                borderRadius: BorderRadius.circular(12.r),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12.r),
                  onTap: () async {
                    final room = unreadRoom;
                    if (room?.isGlobal == true) {
                      await Navigator.pushNamed(
                        context,
                        AppRoutes.globalChat,
                        arguments: primaryTeamId,
                      );
                    } else if (room?.otherTeamId != null &&
                        room?.teamId != null) {
                      await Navigator.pushNamed(
                        context,
                        AppRoutes.teamDirectChat,
                        arguments: TeamDirectChatArgs(
                          teamId: room!.teamId!,
                          otherTeamId: room.otherTeamId!,
                        ),
                      );
                    } else if ((room?.teamId ?? primaryTeamId)
                        case final teamId?) {
                      await Navigator.pushNamed(
                        context,
                        AppRoutes.teamChat,
                        arguments: teamId,
                      );
                    } else {
                      await Navigator.pushNamed(context, AppRoutes.globalChat);
                    }
                    if (context.mounted) {
                      await context.read<ChatUnreadCubit>().load();
                    }
                  },
                  child: SizedBox(
                    width: 44.r,
                    height: 44.r,
                    child: Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.none,
                      children: [
                        Icon(
                          AppIcons.chatBubbleOutline,
                          size: 26.r,
                          color: AppColors.brandNavy,
                        ),
                        if (unreadCount > 0)
                          PositionedDirectional(
                            end: -3.r,
                            top: -3.r,
                            child: Container(
                              constraints: BoxConstraints(
                                minWidth: 16.r,
                                minHeight: 16.r,
                              ),
                              padding: EdgeInsets.symmetric(horizontal: 3.w),
                              decoration: const BoxDecoration(
                                color: AppColors.brandRed,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                unreadCount > 99 ? '99+' : '$unreadCount',
                                style: TextStyle(
                                  color: AppColors.white,
                                  fontSize: 9.sp,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
  );
}
