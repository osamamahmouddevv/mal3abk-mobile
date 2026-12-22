import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/animations/ball_refresh_indicator.dart';
import '../../../../core/widgets/fade_slide_in_widget.dart';
import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/utils/cairo_time.dart';
import '../../../../core/widgets/app_badge_widget.dart';
import '../../../../core/widgets/custom_card_widget.dart';
import '../../../../core/widgets/custom_state_widget.dart';
import '../../../../core/widgets/shimmer_list_skeleton_widget.dart';
import '../../data/models/global_challenge_model.dart';
import '../../data/models/team_challenge_model.dart';
import '../cubit/all_challenges_cubit.dart';
import '../cubit/all_challenges_state.dart';
import '../../../../core/styles/app_icons.dart';

class AllChallengesTabWidget extends StatefulWidget {
  const AllChallengesTabWidget({super.key});

  @override
  State<AllChallengesTabWidget> createState() => _AllChallengesTabWidgetState();
}

class _AllChallengesTabWidgetState extends State<AllChallengesTabWidget> {
  ChallengeStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AllChallengesCubit>();

    return BlocBuilder<AllChallengesCubit, AllChallengesState>(
      builder: (context, state) {
        void pick(ChallengeStatus? value) {
          setState(() => _filter = value);
          cubit.load(status: value);
        }

        return switch (state) {
          // The filter stays on screen when nothing matches, so the player can
          // switch back instead of being stuck on an empty page.
          AllChallengesSuccess(:final items) when items.isEmpty =>
            BallRefreshIndicator(
              onRefresh: () => cubit.load(status: _filter),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 24.h),
                children: [
                  _GlobalChallengeFilterBar(selected: _filter, onChanged: pick),
                  hSpace(40),
                  _EmptyChallenges(
                    filtered: _filter != null,
                    onShowAll: () => pick(null),
                  ),
                ],
              ),
            ),
          AllChallengesSuccess(
            :final items,
            :final hasMore,
            :final isLoadingMore,
          ) =>
            BallRefreshIndicator(
              onRefresh: () => cubit.load(status: _filter),
              child: NotificationListener<ScrollNotification>(
                onNotification: (notification) {
                  if (hasMore && notification.metrics.extentAfter < 300) {
                    cubit.loadMore();
                  }
                  return false;
                },
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 24.h),
                  children: [
                    _GlobalChallengeFilterBar(
                      selected: _filter,
                      onChanged: pick,
                    ),
                    hSpace(12),
                    Text(
                      'teams.list.challenges_title'.tr(context: context),
                      style: AppTextStyles.font18Bold,
                    ),
                    hSpace(10),
                    for (final (index, challenge) in items.indexed)
                      FadeSlideInWidget(
                        index: index,
                        child: _GlobalChallengeCard(challenge: challenge),
                      ),
                    if (hasMore && isLoadingMore)
                      const ShimmerListSkeletonWidget(
                        itemHeight: 112,
                        itemCount: 1,
                        padding: EdgeInsets.only(top: 12),
                      ),
                  ],
                ),
              ),
            ),
          AllChallengesError(:final message) => CustomStateWidget(
            title: message.tr(context: context),
            description: '',
            actionText: 'common.retry'.tr(context: context),
            onActionTap: () => cubit.load(status: _filter),
          ),
          _ => const ShimmerListSkeletonWidget(itemHeight: 112, itemCount: 4),
        };
      },
    );
  }
}

class _GlobalChallengeFilterBar extends StatelessWidget {
  const _GlobalChallengeFilterBar({
    required this.selected,
    required this.onChanged,
  });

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

class _GlobalChallengeCard extends StatelessWidget {
  const _GlobalChallengeCard({required this.challenge});

  final GlobalChallengeModel challenge;

  @override
  Widget build(BuildContext context) {
    final languageCode = context.locale.languageCode;
    return CustomCardWidget(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(14.w),
      borderRadius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: AppColors.lightSurface,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  AppIcons.sportsSoccerRounded,
                  color: AppColors.brandNavy,
                  size: 20.r,
                ),
              ),
              hSpace(8),
              Expanded(
                child: Text(
                  'teams.list.challenge_pair'.tr(
                    context: context,
                    args: [
                      challenge.challengerTeamName,
                      challenge.challengedTeamName,
                    ],
                  ),
                  style: AppTextStyles.font15Bold,
                ),
              ),
              AppBadgeWidget(
                text: 'matches.challenge.status.${challenge.status.name}'.tr(
                  context: context,
                ),
                type: _badgeType(challenge.status),
              ),
            ],
          ),
          hSpace(12),
          Row(
            children: [
              Icon(
                AppIcons.calendarTodayOutlined,
                color: AppColors.textSecondary,
                size: 16.r,
              ),
              hSpace(6),
              Expanded(
                child: Text(
                  CairoTime.dayAndTime(challenge.proposedDateUtc, languageCode),
                  style: AppTextStyles.font12Medium,
                ),
              ),
              Text(
                'matches.minutes'.tr(
                  context: context,
                  args: [challenge.proposedDurationMinutes.toString()],
                ),
                style: AppTextStyles.font11Regular,
              ),
            ],
          ),
          if (challenge.proposedVenueName case final venueName?) ...[
            hSpace(7),
            Row(
              children: [
                Icon(
                  AppIcons.locationOnOutlined,
                  color: AppColors.textSecondary,
                  size: 16.r,
                ),
                hSpace(6),
                Expanded(
                  child: Text(venueName, style: AppTextStyles.font12Regular),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  AppBadgeType _badgeType(ChallengeStatus status) => switch (status) {
    ChallengeStatus.pending ||
    ChallengeStatus.counterProposed => AppBadgeType.warning,
    ChallengeStatus.accepted => AppBadgeType.success,
    ChallengeStatus.declined ||
    ChallengeStatus.cancelled ||
    ChallengeStatus.expired => AppBadgeType.neutral,
  };
}

/// Nothing to show: with a status picked, says so and offers every
/// challenge; without one, explains challenges appear once teams play.
class _EmptyChallenges extends StatelessWidget {
  const _EmptyChallenges({required this.filtered, required this.onShowAll});

  final bool filtered;
  final VoidCallback onShowAll;

  @override
  Widget build(BuildContext context) => CustomStateWidget(
    icon: const Icon(AppIcons.sportsSoccerOutlined, size: 48),
    title:
        (filtered
                ? 'teams.list.challenges_empty_filtered'
                : 'teams.list.challenges_empty')
            .tr(context: context),
    description: 'teams.list.challenges_empty_desc'.tr(context: context),
    actionText: filtered
        ? 'matches.challenge_filters.show_all'.tr(context: context)
        : null,
    onActionTap: filtered ? onShowAll : null,
  );
}
