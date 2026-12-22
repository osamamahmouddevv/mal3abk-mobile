import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/extensions/app_display_extensions.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/utils/cairo_time.dart';
import '../../../../core/widgets/custom_app_bar_widget.dart';
import '../../../../core/widgets/custom_text_form_field.dart';
import '../../../../core/widgets/mal3abak_loading_widget.dart';
import '../../../chat/presentation/screens/team_chat_screen.dart';
import '../../data/models/send_challenge_request_body.dart';
import '../../domain/challenge_venue_choice.dart';
import '../models/team_challenge_opponent.dart';
import '../cubit/send_challenge_cubit.dart';
import '../cubit/team_availability_cubit.dart';
import '../widgets/challenge_schedule_picker_widget.dart';
import '../widgets/challenge_team_picker_bloc_builder.dart';
import '../widgets/challenge_venue_field_widget.dart';
import '../widgets/send_challenge_bloc_listener.dart';
import '../widgets/send_challenge_submit_bloc_builder.dart';
import '../widgets/team_matchup_header_widget.dart';
import '../../../../core/styles/app_icons.dart';

class ChallengeTeamScreen extends HookWidget {
  const ChallengeTeamScreen({required this.opponent, super.key});

  final TeamChallengeOpponent opponent;

  @override
  Widget build(BuildContext context) {
    final lang = context.locale.languageCode;
    final initial = useMemoized(ChallengeSchedulePickerWidget.firstAvailable);
    final myTeamId = useState<String?>(null);
    final day = useState(initial.$1);
    final hour = useState(initial.$2);
    final duration = useState(90);
    final notes = useTextEditingController();
    final venue = useState<ChallengeVenueChoice?>(null);

    useEffect(() {
      final teamId = myTeamId.value;
      if (teamId != null) {
        final fromUtc = CairoTime.toUtc(day.value, 0);
        final toUtc = fromUtc.add(const Duration(days: 1));
        context.read<TeamAvailabilityCubit>().load(
          teamId: opponent.id,
          callerTeamId: teamId,
          fromUtc: fromUtc,
          toUtc: toUtc,
          durationMinutes: duration.value,
        );
      }
      return null;
    }, [myTeamId.value, day.value, duration.value]);

    final kickOffUtc = CairoTime.toUtc(day.value, hour.value);
    final rank = opponent.rank;
    final summary = [
      CairoTime.dayAndTime(kickOffUtc, lang),
      'matches.minutes'.tr(
        context: context,
        args: [duration.value.toLocalizedDigits(lang)],
      ),
    ].join(' · ');

    void submit() {
      final teamId = myTeamId.value;
      if (teamId == null) return;
      HapticFeedback.lightImpact();
      FocusScope.of(context).unfocus();
      context.read<SendChallengeCubit>().send(
        SendChallengeRequestBody(
          challengerTeamId: teamId,
          challengedTeamId: opponent.id,
          proposedDateUtc: kickOffUtc,
          durationMinutes: duration.value,
          proposedVenueId: venue.value?.venueId,
          proposedVenueName: venue.value?.venueName,
          externalVenue: venue.value?.externalVenue,
          notes: notes.text,
        ),
      );
    }

    return SendChallengeBlocListener(
      opponentName: opponent.name,
      child: Scaffold(
        backgroundColor: AppColors.pageBackground,
        appBar: CustomAppBarWidget(
          title: 'matches.challenge_team_title'.tr(context: context),
        ),
        bottomNavigationBar: SendChallengeSubmitBlocBuilder(
          summary: summary,
          onSubmit: myTeamId.value == null ? null : submit,
        ),
        body: SafeArea(
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            children: [
              Hero(
                tag: 'team-${opponent.id}',
                child: TeamMatchupHeaderWidget(
                  homeName: 'matches.challenge.my_team'.tr(context: context),
                  awayName: opponent.name,
                  center: 'common.vs'.tr(context: context),
                  awayCaption: rank > 0
                      ? 'teams.profile.rank_badge'.tr(
                          context: context,
                          args: [rank.toLocalizedDigits(lang), opponent.city],
                        )
                      : opponent.city,
                ),
              ),
              hSpace(18),
              ChallengeTeamPickerBlocBuilder(
                opponentId: opponent.id,
                selectedTeamId: myTeamId.value,
                onSelected: (id) => myTeamId.value = id,
              ),
              if (myTeamId.value != null) ...[
                FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.lightSurface,
                    foregroundColor: AppColors.brandNavy,
                    minimumSize: Size.fromHeight(46.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                  ),
                  onPressed: () => Navigator.pushNamed(
                    context,
                    AppRoutes.teamDirectChat,
                    arguments: TeamDirectChatArgs(
                      teamId: myTeamId.value!,
                      otherTeamId: opponent.id,
                    ),
                  ),
                  icon: const Icon(AppIcons.forumOutlined),
                  label: Text(
                    'matches.challenge.contact_team'.tr(context: context),
                  ),
                ),
                hSpace(10),
                const _TeamAvailabilityCard(),
                hSpace(18),
              ],
              ChallengeSchedulePickerWidget(
                day: day.value,
                hour: hour.value,
                durationMinutes: duration.value,
                onDayChanged: (value) {
                  day.value = value;
                  if (value == CairoTime.today() &&
                      hour.value <= CairoTime.now().hour) {
                    hour.value = ChallengeSchedulePickerWidget.firstAvailable(
                      preferredHour: hour.value,
                    ).$2;
                  }
                },
                onHourChanged: (value) => hour.value = value,
                onDurationChanged: (value) => duration.value = value,
              ),
              hSpace(18),
              Text(
                'matches.venue.section'.tr(context: context),
                style: AppTextStyles.font15Bold,
              ),
              hSpace(10),
              ChallengeVenueFieldWidget(
                choice: venue.value,
                onChanged: (value) => venue.value = value,
              ),
              hSpace(18),
              Text(
                'matches.challenge.notes'.tr(context: context),
                style: AppTextStyles.font15Bold,
              ),
              hSpace(10),
              CustomTextFormField(
                controller: notes,
                hintText: 'matches.challenge.notes_hint'.tr(context: context),
                minLines: 2,
                maxLines: 4,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TeamAvailabilityCard extends StatelessWidget {
  const _TeamAvailabilityCard();

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<TeamAvailabilityCubit, TeamAvailabilityState>(
    builder: (context, state) {
      final child = switch (state) {
        TeamAvailabilityLoading() => const SizedBox(
          height: 42,
          child: Center(child: Mal3abakLoadingWidget()),
        ),
        TeamAvailabilitySuccess(:final value) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'matches.challenge.available_times'.tr(context: context),
              style: AppTextStyles.font14SemiBold,
            ),
            const SizedBox(height: 8),
            if (value.availableStartsUtc.isEmpty)
              Text(
                'matches.challenge.no_available_times'.tr(context: context),
                style: AppTextStyles.font13Regular,
              )
            else
              LayoutBuilder(
                builder: (context, constraints) {
                  final gap = 8.w;
                  final columns =
                      (constraints.maxWidth /
                              (MediaQuery.textScalerOf(context).scale(76.sp) +
                                  gap))
                          .floor()
                          .clamp(1, 3);
                  final width =
                      (constraints.maxWidth - gap * (columns - 1)) / columns;
                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: [
                      for (final start in value.availableStartsUtc.take(12))
                        Container(
                          width: width,
                          alignment: Alignment.center,
                          padding: EdgeInsets.symmetric(vertical: 8.h),
                          decoration: BoxDecoration(
                            color: AppColors.lightSurface,
                            borderRadius: BorderRadius.circular(9.r),
                          ),
                          child: Text(
                            CairoTime.time(start, context.locale.languageCode),
                            style: AppTextStyles.font13SemiBold,
                            textAlign: TextAlign.center,
                          ),
                        ),
                    ],
                  );
                },
              ),
          ],
        ),
        TeamAvailabilityError(:final message) => Text(
          message.tr(),
          style: AppTextStyles.font13Regular.copyWith(color: AppColors.redText),
        ),
        _ => const SizedBox.shrink(),
      };

      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderInput),
        ),
        child: child,
      );
    },
  );
}
