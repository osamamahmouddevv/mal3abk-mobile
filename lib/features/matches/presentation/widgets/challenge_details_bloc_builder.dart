import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/widgets/alert_banner_widget.dart';
import '../../../../core/widgets/custom_state_widget.dart';
import '../../../chat/presentation/screens/team_chat_screen.dart';
import '../../data/models/team_challenge_model.dart';
import '../../domain/match_progress.dart';
import '../cubit/challenge_details_cubit.dart';
import '../cubit/challenge_details_state.dart';
import 'challenge_info_card_widget.dart';
import 'match_details_skeleton_widget.dart';
import 'match_progress_widget.dart';
import 'team_matchup_header_widget.dart';
import '../../../../core/animations/ball_refresh_indicator.dart';
import 'challenge_history_card_widget.dart';
import 'deposit_commitment_report_button.dart';

class ChallengeDetailsBlocBuilder extends StatelessWidget {
  const ChallengeDetailsBlocBuilder({required this.challengeId, super.key});

  final String challengeId;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ChallengeDetailsCubit>();
    return BlocBuilder<ChallengeDetailsCubit, ChallengeDetailsState>(
      builder: (context, state) {
        return switch (state) {
          ChallengeDetailsSuccess(:final details) => BallRefreshIndicator(
            onRefresh: () => cubit.load(challengeId),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              children: [
                TeamMatchupHeaderWidget(
                  homeName: details.challenge.challengerTeamName ?? '',
                  awayName: details.challenge.challengedTeamName ?? '',
                  center: 'common.vs'.tr(context: context),
                  homeCaption:
                      details.myTeam?.id == details.challenge.challengerTeamId
                      ? 'matches.challenge.your_team'.tr(context: context)
                      : null,
                  awayCaption:
                      details.myTeam?.id == details.challenge.challengedTeamId
                      ? 'matches.challenge.your_team'.tr(context: context)
                      : null,
                ),
                hSpace(14),
                MatchProgressWidget(
                  steps: MatchProgress.forChallenge(
                    details.challenge,
                    canRespond: details.canRespond,
                  ),
                  onPitchChat:
                      details.challenge.status == ChallengeStatus.accepted &&
                          details.myTeam != null
                      ? () {
                          final challenge = details.challenge;
                          final otherTeamId =
                              details.myTeam!.id == challenge.challengerTeamId
                              ? challenge.challengedTeamId
                              : challenge.challengerTeamId;
                          Navigator.pushNamed(
                            context,
                            AppRoutes.teamDirectChat,
                            arguments: TeamDirectChatArgs(
                              teamId: details.myTeam!.id,
                              otherTeamId: otherTeamId,
                            ),
                          );
                        }
                      : null,
                ),
                hSpace(14),
                ChallengeHistoryCardWidget(challengeId: challengeId),
                hSpace(14),
                if (details.challenge.status == ChallengeStatus.accepted &&
                    details.challenge.matchId != null) ...[
                  AlertBannerWidget(
                    message: 'matches.challenge.accepted_note'.tr(
                      context: context,
                    ),
                  ),
                  hSpace(14),
                ],
                ChallengeInfoCardWidget(challenge: details.challenge),
                if (details.challenge.status == ChallengeStatus.accepted &&
                    details.myTeam?.isLeader == true) ...[
                  hSpace(12),
                  DepositCommitmentReportButton(
                    challengeId: details.challenge.id,
                    reporterTeamId: details.myTeam!.id,
                    challengerTeamId: details.challenge.challengerTeamId,
                    challengedTeamId: details.challenge.challengedTeamId,
                  ),
                ],
              ],
            ),
          ),
          ChallengeDetailsError(:final message) => CustomStateWidget(
            title: message.tr(context: context),
            description: '',
            actionText: 'common.retry'.tr(context: context),
            onActionTap: () => cubit.load(challengeId),
          ),
          _ => const MatchDetailsSkeletonWidget(),
        };
      },
    );
  }
}
