import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/widgets/fade_slide_in_widget.dart';
import '../cubit/my_teams_cubit.dart';
import '../cubit/my_teams_state.dart';
import 'teams_action_card_widget.dart';
import '../../../../core/styles/app_icons.dart';

/// "New team" and "join by code" as two cards under the teams title.
class TeamsQuickActionsWidget extends StatelessWidget {
  const TeamsQuickActionsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 2.h, 16.w, 8.h),
      child: Column(
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: FadeSlideInWidget(
                    child: TeamsActionCardWidget(
                      filled: true,
                      icon: AppIcons.addRounded,
                      title: 'teams.list.new_team'.tr(context: context),
                      hint: 'teams.list.new_team_hint'.tr(context: context),
                      onTap: () =>
                          Navigator.of(context).pushNamed(AppRoutes.createTeam),
                    ),
                  ),
                ),
                vSpace(10),
                Expanded(
                  child: FadeSlideInWidget(
                    index: 1,
                    child: TeamsActionCardWidget(
                      icon: AppIcons.vpnKeyOutlined,
                      title: 'teams.list.join_code'.tr(context: context),
                      hint: 'teams.list.join_code_hint'.tr(context: context),
                      onTap: () => Navigator.of(
                        context,
                      ).pushNamed(AppRoutes.joinTeamByCode),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 10.h),
          FadeSlideInWidget(
            index: 2,
            child: TeamsActionCardWidget(
              icon: AppIcons.forumOutlined,
              title: 'teams.list.global_chat'.tr(context: context),
              hint: 'teams.list.global_chat_hint'.tr(context: context),
              onTap: () {
                final state = context.read<MyTeamsCubit>().state;
                final teamId = switch (state) {
                  MyTeamsSuccess(:final teams) when teams.isNotEmpty =>
                    teams.first.id,
                  _ => null,
                };
                Navigator.of(
                  context,
                ).pushNamed(AppRoutes.globalChat, arguments: teamId);
              },
            ),
          ),
        ],
      ),
    );
  }
}
