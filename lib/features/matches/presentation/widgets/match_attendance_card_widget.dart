import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/extensions/app_display_extensions.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/utils/media_url.dart';
import '../../../../core/widgets/custom_card_widget.dart';
import '../../../../core/widgets/initials_avatar_widget.dart';
import '../../../../core/widgets/mal3abak_loading_widget.dart';
import '../cubit/match_attendance_cubit.dart';
import '../../data/models/match_attendance_model.dart';

class MatchAttendanceCardWidget extends StatelessWidget {
  const MatchAttendanceCardWidget({required this.matchId, super.key});

  final String matchId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MatchAttendanceCubit, MatchAttendanceState>(
      builder: (context, state) => switch (state) {
        MatchAttendanceSuccess(:final summary, :final isSaving) => _SuccessCard(
          summary: summary,
          isSaving: isSaving,
        ),
        MatchAttendanceError() => _ErrorCard(
          onRetry: () => context.read<MatchAttendanceCubit>().load(matchId),
        ),
        _ => const _LoadingCard(),
      },
    );
  }
}

class _SuccessCard extends StatelessWidget {
  const _SuccessCard({required this.summary, required this.isSaving});

  final MatchAttendanceSummaryModel summary;
  final bool isSaving;

  @override
  Widget build(BuildContext context) {
    String t(String key) =>
        'matches.match.attendance.$key'.tr(context: context);
    final selected = summary.myStatus;
    final groups = <({int status, int count, Color color})>[
      (
        status: MatchAttendanceStatus.going,
        count: summary.goingCount,
        color: AppColors.successGreen,
      ),
      (
        status: MatchAttendanceStatus.maybe,
        count: summary.maybeCount,
        color: AppColors.accentGold,
      ),
      (
        status: MatchAttendanceStatus.notGoing,
        count: summary.notGoingCount,
        color: AppColors.brandRed,
      ),
    ];

    return CustomCardWidget(
      padding: EdgeInsets.all(14.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 40.r,
                height: 40.r,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.brandPrimaryLight.withValues(alpha: .1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.groups_rounded,
                  color: AppColors.brandNavy,
                  size: 22.r,
                ),
              ),
              vSpace(10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t('title'), style: AppTextStyles.font16Bold),
                    hSpace(2),
                    Text(t('subtitle'), style: AppTextStyles.font12Regular),
                  ],
                ),
              ),
              if (isSaving)
                SizedBox(
                  width: 18.r,
                  height: 18.r,
                  child: const Mal3abakLoadingWidget(),
                ),
            ],
          ),
          hSpace(14),
          Row(
            children: groups
                .map(
                  (group) => Expanded(
                    child: Padding(
                      padding: EdgeInsetsDirectional.only(
                        end: group.status == MatchAttendanceStatus.notGoing
                            ? 0
                            : 6.w,
                      ),
                      child: _StatusButton(
                        status: group.status,
                        count: group.count,
                        selected: selected == group.status,
                        color: group.color,
                        label: t(_labelKey(group.status)),
                        enabled: !isSaving,
                        onTap: () => context
                            .read<MatchAttendanceCubit>()
                            .setStatus(group.status),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          hSpace(14),
          AnimatedSize(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: summary.items.isEmpty
                ? Padding(
                    padding: EdgeInsets.symmetric(vertical: 6.h),
                    child: Text(
                      t('empty'),
                      textAlign: TextAlign.center,
                      style: AppTextStyles.font12Regular,
                    ),
                  )
                : Column(
                    children: [
                      Row(
                        children: [
                          Text(t('players'), style: AppTextStyles.font13Bold),
                          const Spacer(),
                          Text(
                            summary.totalCount.toLocalizedDigits(
                              context.locale.languageCode,
                            ),
                            style: AppTextStyles.font12SemiBold.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      hSpace(8),
                      ...summary.items.take(8).map(_PlayerRow.new),
                      if (summary.items.length > 8)
                        Padding(
                          padding: EdgeInsets.only(top: 6.h),
                          child: Text(
                            '+${(summary.items.length - 8).toLocalizedDigits(context.locale.languageCode)}',
                            style: AppTextStyles.font12SemiBold.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  String _labelKey(int status) => switch (status) {
    MatchAttendanceStatus.going => 'going',
    MatchAttendanceStatus.maybe => 'maybe',
    _ => 'not_going',
  };
}

class _StatusButton extends StatelessWidget {
  const _StatusButton({
    required this.status,
    required this.count,
    required this.selected,
    required this.color,
    required this.label,
    required this.enabled,
    required this.onTap,
  });

  final int status;
  final int count;
  final bool selected;
  final Color color;
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: selected ? color : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: selected ? color : AppColors.borderCard),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(12.r),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 9.h, horizontal: 4.w),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              transitionBuilder: (child, animation) => ScaleTransition(
                scale: animation,
                child: FadeTransition(opacity: animation, child: child),
              ),
              child: Column(
                key: ValueKey('$status-$selected-$count'),
                children: [
                  Text(
                    count.toLocalizedDigits(context.locale.languageCode),
                    style: AppTextStyles.font15Bold.copyWith(
                      color: selected ? AppColors.white : color,
                    ),
                  ),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.font11Bold.copyWith(
                      color: selected
                          ? AppColors.white
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PlayerRow extends StatelessWidget {
  const _PlayerRow(this.player);

  final MatchAttendanceModel player;

  @override
  Widget build(BuildContext context) {
    final color = switch (player.status) {
      MatchAttendanceStatus.going => AppColors.successGreen,
      MatchAttendanceStatus.maybe => AppColors.accentGold,
      _ => AppColors.brandRed,
    };
    return Padding(
      padding: EdgeInsets.only(bottom: 7.h),
      child: Row(
        children: [
          if (MediaUrl.resolve(player.avatarUrl) case final avatarUrl?)
            CircleAvatar(
              radius: 14.r,
              backgroundColor: AppColors.lightSurface,
              backgroundImage: NetworkImage(avatarUrl),
            )
          else
            InitialsAvatarWidget(
              initials: player.playerName.initials,
              color: AppColors.brandNavy,
              size: 28,
              textStyle: AppTextStyles.font11Bold,
            ),
          vSpace(8),
          Expanded(
            child: Text(
              player.playerName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.font13Regular.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Container(
            width: 7.r,
            height: 7.r,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        ],
      ),
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) {
    return CustomCardWidget(
      padding: EdgeInsets.all(14.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(height: 20.h, width: 160.w, color: AppColors.lightSurface),
          hSpace(12),
          Row(
            children: List.generate(
              3,
              (_) => Expanded(
                child: Padding(
                  padding: EdgeInsetsDirectional.only(end: 6.w),
                  child: Container(height: 60.h, color: AppColors.lightSurface),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return CustomCardWidget(
      padding: EdgeInsets.all(14.w),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded, color: AppColors.textMuted),
          vSpace(8),
          Expanded(
            child: Text(
              'matches.match.attendance.load_error'.tr(context: context),
              style: AppTextStyles.font12Regular,
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: Text('common.retry'.tr(context: context)),
          ),
        ],
      ),
    );
  }
}
