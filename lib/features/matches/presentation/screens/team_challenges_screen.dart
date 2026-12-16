import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/animations/ball_refresh_indicator.dart';
import '../../../../core/app/app_spaces.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/utils/cairo_time.dart';
import '../../../../core/widgets/app_badge_widget.dart';
import '../../../../core/widgets/custom_app_bar_widget.dart';
import '../../../../core/widgets/custom_card_widget.dart';
import '../../../../core/widgets/custom_state_widget.dart';
import '../../../../core/widgets/mal3abak_loading_widget.dart';
import '../../data/models/team_challenge_model.dart';
import '../cubit/team_challenges_cubit.dart';
import '../cubit/team_challenges_state.dart';

class TeamChallengesScreen extends StatefulWidget {
  const TeamChallengesScreen({required this.teamId, super.key});

  final String teamId;

  @override
  State<TeamChallengesScreen> createState() => _TeamChallengesScreenState();
}

class _TeamChallengesScreenState extends State<TeamChallengesScreen> {
  ChallengeStatus? _filter;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: CustomAppBarWidget(
        title: 'matches.challenges_title'.tr(context: context),
      ),
      body: SafeArea(
        child: BlocBuilder<TeamChallengesCubit, TeamChallengesState>(
          builder: (context, state) {
            if (state is TeamChallengesError) {
              return CustomStateWidget(
                title: state.message.tr(context: context),
                description: '',
                actionText: 'common.retry'.tr(context: context),
                onActionTap: () =>
                    context.read<TeamChallengesCubit>().load(widget.teamId),
              );
            }
            if (state is! TeamChallengesSuccess) {
              return const Center(child: Mal3abakLoadingWidget());
            }

            final items = _filter == null
                ? state.challenges
                : state.challenges
                      .where((item) => item.status == _filter)
                      .toList();
            return BallRefreshIndicator(
              onRefresh: () =>
                  context.read<TeamChallengesCubit>().load(widget.teamId),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
                children: [
                  _FilterBar(
                    selected: _filter,
                    onChanged: (value) => setState(() => _filter = value),
                  ),
                  hSpace(12),
                  if (items.isEmpty)
                    CustomStateWidget(
                      title: 'matches.no_challenges'.tr(context: context),
                      description: '',
                    )
                  else
                    CustomCardWidget(
                      padding: EdgeInsets.zero,
                      borderRadius: 18,
                      child: Column(
                        children: [
                          for (final (index, challenge) in items.indexed)
                            _ChallengeRow(
                              challenge: challenge,
                              showDivider: index < items.length - 1,
                              onTap: () async {
                                await Navigator.of(context).pushNamed(
                                  AppRoutes.challengeDetails,
                                  arguments: challenge.id,
                                );
                                if (context.mounted) {
                                  context.read<TeamChallengesCubit>().load(
                                    widget.teamId,
                                  );
                                }
                              },
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.selected, required this.onChanged});

  final ChallengeStatus? selected;
  final ValueChanged<ChallengeStatus?> onChanged;

  @override
  Widget build(BuildContext context) {
    final filters = <ChallengeStatus?>[
      null,
      ChallengeStatus.pending,
      ChallengeStatus.counterProposed,
      ChallengeStatus.accepted,
      ChallengeStatus.declined,
      ChallengeStatus.cancelled,
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final filter in filters)
            Padding(
              padding: EdgeInsetsDirectional.only(end: 8.w),
              child: ChoiceChip(
                label: Text(
                  filter == null
                      ? 'matches.challenge_filters.all'.tr(context: context)
                      : 'matches.challenge.status.${filter.name}'.tr(
                          context: context,
                        ),
                ),
                selected: selected == filter,
                onSelected: (_) => onChanged(filter),
                selectedColor: AppColors.brandNavy,
                labelStyle: AppTextStyles.font12SemiBold.copyWith(
                  color: selected == filter
                      ? AppColors.white
                      : AppColors.textPrimary,
                ),
                backgroundColor: AppColors.white,
                side: const BorderSide(color: AppColors.border),
              ),
            ),
        ],
      ),
    );
  }
}

class _ChallengeRow extends StatelessWidget {
  const _ChallengeRow({
    required this.challenge,
    required this.showDivider,
    required this.onTap,
  });

  final TeamChallengeModel challenge;
  final bool showDivider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = challenge.isOpen
        ? (challenge.isMyTurn ? AppBadgeType.error : AppBadgeType.warning)
        : AppBadgeType.neutral;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        decoration: BoxDecoration(
          border: showDivider
              ? const Border(bottom: BorderSide(color: AppColors.lightSurface))
              : null,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${challenge.challengerTeamName ?? '—'} ${'common.vs'.tr(context: context)} ${challenge.challengedTeamName ?? '—'}',
                    style: AppTextStyles.font14SemiBold,
                  ),
                  hSpace(4),
                  Text(
                    [
                      CairoTime.dayAndTime(
                        challenge.proposedDateUtc,
                        context.locale.languageCode,
                      ),
                      ?challenge.proposedVenueName,
                    ].join(' · '),
                    style: AppTextStyles.font11Regular,
                  ),
                ],
              ),
            ),
            AppBadgeWidget(
              text: 'matches.challenge.status.${challenge.status.name}'.tr(
                context: context,
              ),
              type: type,
            ),
          ],
        ),
      ),
    );
  }
}
