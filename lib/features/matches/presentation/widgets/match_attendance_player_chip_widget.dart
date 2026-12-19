import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../data/models/match_attendance_model.dart';

class MatchAttendancePlayerChipWidget extends StatelessWidget {
  const MatchAttendancePlayerChipWidget({required this.player, super.key});

  final MatchAttendanceModel player;

  @override
  Widget build(BuildContext context) {
    final (
      Color foreground,
      Color background,
      String mark,
    ) = switch (player.status) {
      MatchAttendanceStatus.going => (
        AppColors.successText,
        AppColors.successLight,
        '✓',
      ),
      MatchAttendanceStatus.maybe => (
        AppColors.goldDark,
        AppColors.goldLight,
        '?',
      ),
      _ => (AppColors.redText, AppColors.redLight, '×'),
    };
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 7.h),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            mark,
            style: AppTextStyles.font12Bold.copyWith(color: foreground),
          ),
          vSpace(4),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 130.w),
            child: Text(
              player.playerName.isEmpty
                  ? 'chat.player_fallback'.tr()
                  : player.playerName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.font12SemiBold.copyWith(color: foreground),
            ),
          ),
        ],
      ),
    );
  }
}
