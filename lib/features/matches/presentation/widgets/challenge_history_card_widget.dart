import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/utils/cairo_time.dart';
import '../../../../core/widgets/custom_card_widget.dart';
import '../../data/models/challenge_event_model.dart';
import '../cubit/challenge_history_cubit.dart';
import '../../../../core/styles/app_icons.dart';

class ChallengeHistoryCardWidget extends StatelessWidget {
  const ChallengeHistoryCardWidget({required this.challengeId, super.key});

  final String challengeId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChallengeHistoryCubit, ChallengeHistoryState>(
      builder: (context, state) => switch (state) {
        ChallengeHistorySuccess(:final items) => _HistoryCard(items: items),
        ChallengeHistoryError() => CustomCardWidget(
          child: Row(
            children: [
              const Icon(AppIcons.historyRounded, color: AppColors.textMuted),
              vSpace(8),
              Expanded(
                child: Text(
                  'matches.challenge.history.load_error'.tr(context: context),
                  style: AppTextStyles.font12Regular,
                ),
              ),
              TextButton(
                onPressed: () =>
                    context.read<ChallengeHistoryCubit>().load(challengeId),
                child: Text('common.retry'.tr(context: context)),
              ),
            ],
          ),
        ),
        _ => const _HistorySkeleton(),
      },
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.items});

  final List<ChallengeEventModel> items;

  @override
  Widget build(BuildContext context) {
    final lang = context.locale.languageCode;
    String t(String key) =>
        'matches.challenge.history.$key'.tr(context: context);
    return CustomCardWidget(
      borderRadius: 18,
      padding: EdgeInsets.all(14.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t('title'), style: AppTextStyles.font15Bold),
          hSpace(12),
          if (items.isEmpty)
            Text(t('empty'), style: AppTextStyles.font12Regular)
          else
            ...items.asMap().entries.map(
              (entry) => _HistoryRow(
                event: entry.value,
                label: _eventLabel(t, entry.value),
                time: CairoTime.dayAndTime(entry.value.occurredAtUtc, lang),
                isLast: entry.key == items.length - 1,
              ),
            ),
        ],
      ),
    );
  }

  String _eventLabel(String Function(String) t, ChallengeEventModel event) {
    final team = event.actorTeamName;
    final key = switch (event.eventType) {
      'sent' => 'sent',
      'counter_proposed' => 'counter_proposed',
      'accepted' => 'accepted',
      'declined' => 'declined',
      'cancelled' => 'cancelled',
      _ => 'updated',
    };
    final label = t(key);
    return team == null || team.isEmpty ? label : '$team — $label';
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({
    required this.event,
    required this.label,
    required this.time,
    required this.isLast,
  });

  final ChallengeEventModel event;
  final String label;
  final String time;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(8 * (1 - value), 0),
          child: child,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 22.w,
            child: Column(
              children: [
                Container(
                  width: 10.r,
                  height: 10.r,
                  decoration: const BoxDecoration(
                    color: AppColors.brandRed,
                    shape: BoxShape.circle,
                  ),
                ),
                if (!isLast)
                  Container(
                    width: 1,
                    height: 34.h,
                    color: AppColors.borderInput,
                  ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 10.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: AppTextStyles.font13SemiBold),
                  hSpace(2),
                  Text(time, style: AppTextStyles.font11Regular),
                  if (event.reason case final reason? when reason.isNotEmpty)
                    Text(reason, style: AppTextStyles.font11Regular),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HistorySkeleton extends StatelessWidget {
  const _HistorySkeleton();

  @override
  Widget build(BuildContext context) {
    return CustomCardWidget(
      padding: EdgeInsets.all(14.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(height: 18.h, width: 140.w, color: AppColors.lightSurface),
          hSpace(14),
          ...List.generate(
            3,
            (_) => Padding(
              padding: EdgeInsets.only(bottom: 12.h),
              child: Container(height: 28.h, color: AppColors.lightSurface),
            ),
          ),
        ],
      ),
    );
  }
}
