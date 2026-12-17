import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/extensions/app_display_extensions.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/bottom_action_bar_widget.dart';
import '../../../../core/widgets/custom_app_bar_widget.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/fade_slide_in_widget.dart';
import '../../../../core/widgets/plain_note_box_widget.dart';
import '../widgets/pending_team_invitations_widget.dart';
import '../widgets/team_invite_bloc_builder.dart';
import '../widgets/player_invite_search_widget.dart';

class InvitePlayersArgs {
  const InvitePlayersArgs({required this.teamId, this.teamName});

  final String teamId;
  final String? teamName;
}

class InvitePlayersScreen extends StatefulWidget {
  const InvitePlayersScreen({required this.teamId, this.teamName, super.key});

  final String teamId;
  final String? teamName;

  @override
  State<InvitePlayersScreen> createState() => _InvitePlayersScreenState();
}

class _InvitePlayersScreenState extends State<InvitePlayersScreen> {
  int _sentInvitations = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: CustomAppBarWidget(
        title: 'teams.invite.title'.tr(context: context),
        subtitle: widget.teamName,
      ),
      bottomNavigationBar: BottomActionBarWidget(
        child: CustomButton(
          text: 'teams.invite.done'.tr(context: context),
          type: CustomButtonType.secondary,
          height: 52.h,
          borderRadius: 16,
          textStyle: AppTextStyles.font16Bold.copyWith(color: AppColors.white),
          onTap: () => Navigator.of(context).pushReplacementNamed(
            AppRoutes.manageMembers,
            arguments: widget.teamId,
          ),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16.w, 17.h, 16.w, 16.h),
        children: [
          FadeSlideInWidget(
            child: TeamInviteBlocBuilder(teamId: widget.teamId),
          ),
          hSpace(14),
          FadeSlideInWidget(
            index: 1,
            child: PlayerInviteSearchWidget(
              teamId: widget.teamId,
              onInvitationSent: () => setState(() => _sentInvitations++),
            ),
          ),
          hSpace(14),
          PendingTeamInvitationsWidget(
            key: ValueKey(_sentInvitations),
            teamId: widget.teamId,
          ),
          if (_sentInvitations > 0) ...[
            hSpace(14),
            PlainNoteBoxWidget(
              text: 'teams.invite.sent_summary'.tr(
                context: context,
                args: [
                  _sentInvitations.toLocalizedDigits(
                    context.locale.languageCode,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
