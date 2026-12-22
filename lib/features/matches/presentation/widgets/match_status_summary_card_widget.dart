import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/utils/cairo_time.dart';
import '../../../../core/widgets/app_badge_widget.dart';
import '../../../../core/widgets/custom_card_widget.dart';
import '../../data/models/match_model.dart';
import '../../../../core/styles/app_icons.dart';

class MatchStatusSummaryCardWidget extends StatelessWidget {
  const MatchStatusSummaryCardWidget({
    required this.match,
    required this.onChatTap,
    super.key,
  });

  final MatchModel match;
  final VoidCallback? onChatTap;

  @override
  Widget build(BuildContext context) {
    String t(String key, [List<String> args = const []]) =>
        'matches.match.$key'.tr(context: context, args: args);
    final booked = match.hasPitchBooked;
    final kickoff = CairoTime.dayAndTime(
      match.scheduledStartUtc,
      context.locale.languageCode,
    );
    final deadline = CairoTime.dayAndTime(
      match.bookingDeadlineUtc ??
          match.scheduledStartUtc.subtract(const Duration(hours: 1)),
      context.locale.languageCode,
    );
    final noteKey =
        match.status == MatchModel.cancelled &&
            match.cancellationKind == MatchModel.cancelNotBooked
        ? 'matches.progress.note_cancelled_not_booked'
        : !booked && match.status == MatchModel.scheduled
        ? (match.venueName == null
              ? 'matches.match.choose_pitch_in_chat'
              : 'matches.match.book_pitch_by')
        : null;
    final noteArgs = noteKey == 'matches.progress.note_cancelled_not_booked'
        ? [kickoff, deadline]
        : noteKey == 'matches.match.book_pitch_by'
        ? [deadline, kickoff]
        : const <String>[];
    final failed = match.status == MatchModel.cancelled;

    return CustomCardWidget(
      borderRadius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  t('challenge_label'),
                  style: AppTextStyles.font13Regular,
                ),
              ),
              AppBadgeWidget(
                text: t(
                  match.status == MatchModel.cancelled
                      ? 'status.cancelled'
                      : 'challenge_accepted',
                ),
                type: match.status == MatchModel.cancelled
                    ? AppBadgeType.error
                    : AppBadgeType.success,
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 10.h),
            child: const Divider(height: 1, color: AppColors.border),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  t('pitch_booking'),
                  style: AppTextStyles.font13SemiBold,
                ),
              ),
              AppBadgeWidget(
                text: t(booked ? 'pitch_booked' : 'pitch_not_booked'),
                type: booked
                    ? AppBadgeType.success
                    : failed
                    ? AppBadgeType.error
                    : AppBadgeType.warning,
              ),
              if (onChatTap != null) ...[
                vSpace(4),
                IconButton(
                  onPressed: onChatTap,
                  tooltip: 'matches.progress.chat_about_pitch'.tr(
                    context: context,
                  ),
                  visualDensity: VisualDensity.compact,
                  icon: Icon(AppIcons.chatBubbleOutlineRounded, size: 19.r),
                ),
              ],
            ],
          ),
          if (noteKey != null) ...[
            hSpace(8),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: failed ? AppColors.redLight : AppColors.goldLight,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Text(
                noteKey.startsWith('matches.')
                    ? noteKey.tr(context: context, args: noteArgs)
                    : t(noteKey, noteArgs),
                style: AppTextStyles.font12SemiBold.copyWith(
                  color: failed ? AppColors.redText : AppColors.goldDark,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
