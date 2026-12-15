import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/extensions/app_display_extensions.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/utils/cairo_time.dart';
import '../../../../core/widgets/custom_card_widget.dart';
import '../../../../core/widgets/custom_state_widget.dart';
import '../cubit/match_details_cubit.dart';
import '../cubit/match_details_state.dart';
import '../../domain/match_progress.dart';
import 'match_details_skeleton_widget.dart';
import 'match_hour_taken_card_widget.dart';
import 'match_withdraw_widget.dart';
import 'match_progress_widget.dart';
import 'match_venue_card_widget.dart';
import 'match_status_badge_widget.dart';
import 'match_status_banner_widget.dart';
import 'team_matchup_header_widget.dart';
import '../../../../core/animations/ball_refresh_indicator.dart';
import 'match_booking_action_widget.dart';
import 'match_payment_warning_widget.dart';
import 'match_attendance_card_widget.dart';

class MatchDetailsBlocBuilder extends StatelessWidget {
  const MatchDetailsBlocBuilder({required this.matchId, super.key});

  final String matchId;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<MatchDetailsCubit>();
    final lang = context.locale.languageCode;
    return BlocBuilder<MatchDetailsCubit, MatchDetailsState>(
      builder: (context, state) {
        return switch (state) {
          MatchDetailsSuccess(:final details) => () {
            final match = details.match;
            String t(String key) => 'matches.match.$key'.tr(context: context);
            return BallRefreshIndicator(
              onRefresh: () => cubit.load(matchId),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                children: [
                  TeamMatchupHeaderWidget(
                    homeName: match.homeTeamName,
                    awayName: match.awayTeamName,
                    center: 'common.vs'.tr(context: context),
                    score: match.hasScore
                        ? (
                            match.homeScore!.toLocalizedDigits(lang),
                            match.awayScore!.toLocalizedDigits(lang),
                          )
                        : null,
                    homeCaption: details.myTeam?.id == match.homeTeamId
                        ? 'matches.challenge.your_team'.tr(context: context)
                        : null,
                    awayCaption: details.myTeam?.id == match.awayTeamId
                        ? 'matches.challenge.your_team'.tr(context: context)
                        : null,
                  ),
                  hSpace(14),
                  MatchStatusBannerWidget(
                    details: details,
                    nowUtc: DateTime.now().toUtc(),
                  ),
                  hSpace(14),
                  MatchProgressWidget(
                    steps: MatchProgress.forMatch(
                      match,
                      isMember: details.myTeam != null,
                      nowUtc: DateTime.now().toUtc(),
                      formatTime: (utc) => CairoTime.time(utc, lang),
                    ),
                  ),
                  hSpace(14),
                  MatchAttendanceCardWidget(matchId: matchId),
                  hSpace(14),
                  if (match.isHourTaken && match.venueId != null) ...[
                    MatchHourTakenCardWidget(
                      details: details,
                      onMoved: () => cubit.load(matchId),
                    ),
                    hSpace(14),
                  ],
                  CustomCardWidget(
                    borderRadius: 18,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                CairoTime.dayAndTime(
                                  match.scheduledStartUtc,
                                  lang,
                                ),
                                style: AppTextStyles.font14SemiBold,
                              ),
                            ),
                            MatchStatusBadgeWidget(match: match),
                          ],
                        ),
                        hSpace(8),
                        Text(
                          '${match.venueName ?? t('venue_tbd')} · ${'matches.minutes'.tr(context: context, args: [match.durationMinutes.toLocalizedDigits(lang)])}',
                          style: AppTextStyles.font12Regular,
                        ),
                        if (match.notes case final notes?
                            when notes.isNotEmpty) ...[
                          hSpace(8),
                          Text(notes, style: AppTextStyles.font13Regular),
                        ],
                      ],
                    ),
                  ),
                  if (match.bookingId != null || match.venueId != null) ...[
                    hSpace(14),
                    MatchBookingActionWidget(details: details),
                    hSpace(10),
                    const MatchPaymentWarningWidget(),
                  ],
                  if (match.isExternalVenue) ...[
                    hSpace(14),
                    MatchVenueCardWidget(details: details),
                  ],
                  if (details.canLead &&
                      match.isScheduled &&
                      DateTime.now().toUtc().isBefore(
                        match.scheduledStartUtc,
                      )) ...[
                    hSpace(18),
                    MatchWithdrawWidget(
                      details: details,
                      onWithdrawn: () => cubit.load(matchId),
                    ),
                  ],
                ],
              ),
            );
          }(),
          MatchDetailsError(:final message) => CustomStateWidget(
            title: message.tr(context: context),
            description: '',
            actionText: 'common.retry'.tr(context: context),
            onActionTap: () => cubit.load(matchId),
          ),
          _ => const MatchDetailsSkeletonWidget(),
        };
      },
    );
  }
}
