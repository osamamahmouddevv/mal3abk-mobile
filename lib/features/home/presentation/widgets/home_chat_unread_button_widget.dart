import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/routes/routes.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../chat/presentation/cubit/chat_unread_cubit.dart';
import '../../../chat/presentation/screens/team_chat_screen.dart';

class HomeChatUnreadButtonWidget extends StatelessWidget {
  const HomeChatUnreadButtonWidget({super.key});

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<ChatUnreadCubit, ChatUnreadState>(
    builder: (context, state) {
      final summary = state.summary;
      if (summary == null ||
          summary.totalUnread == 0 ||
          summary.rooms.isEmpty) {
        return const SizedBox.shrink();
      }
      final room = summary.rooms.firstWhere(
        (item) => item.unreadCount > 0,
        orElse: () => summary.rooms.first,
      );
      final isDirect = !room.isGlobal && room.otherTeamId != null;
      return Padding(
        padding: EdgeInsetsDirectional.only(end: 8.w),
        child: Material(
          color: AppColors.lightGrayBackground,
          borderRadius: BorderRadius.circular(12.r),
          child: InkWell(
            borderRadius: BorderRadius.circular(12.r),
            onTap: () {
              if (room.isGlobal) {
                Navigator.pushNamed(context, AppRoutes.globalChat);
                return;
              }
              if (isDirect && room.teamId != null) {
                Navigator.pushNamed(
                  context,
                  AppRoutes.teamDirectChat,
                  arguments: TeamDirectChatArgs(
                    teamId: room.teamId!,
                    otherTeamId: room.otherTeamId!,
                  ),
                );
                return;
              }
              if (room.teamId != null) {
                Navigator.pushNamed(
                  context,
                  AppRoutes.teamChat,
                  arguments: room.teamId,
                );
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
                    Icons.forum_outlined,
                    size: 22.r,
                    color: AppColors.brandNavy,
                  ),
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
                        '${summary.totalMentions > 0 ? summary.totalMentions : summary.totalUnread}',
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
  );
}
