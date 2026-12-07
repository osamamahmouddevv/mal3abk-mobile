import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/extensions/app_display_extensions.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/custom_card_widget.dart';
import '../../domain/match_progress.dart';

/// The road from challenge to played match as numbered steps, with what is
/// needed next (and from whom) under the current one.
class MatchProgressWidget extends StatelessWidget {
  const MatchProgressWidget({required this.steps, super.key});

  final List<ProgressStep> steps;

  @override
  Widget build(BuildContext context) {
    String t(String key, [List<String> args = const []]) =>
        'matches.progress.$key'.tr(context: context, args: args);

    return CustomCardWidget(
      borderRadius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t('title'), style: AppTextStyles.font15Bold),
          hSpace(12),
          for (final (i, step) in steps.indexed)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Column(
                    children: [
                      _Dot(state: step.state, number: i + 1),
                      if (i < steps.length - 1)
                        Expanded(
                          child: Container(
                            width: 2,
                            margin: EdgeInsets.symmetric(vertical: 2.h),
                            color: step.state == ProgressStepState.done
                                ? AppColors.successGreen
                                : AppColors.border,
                          ),
                        ),
                    ],
                  ),
                  vSpace(12),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        top: 3.h,
                        bottom: i < steps.length - 1 ? 14.h : 0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t('steps.${step.title}'),
                            style: switch (step.state) {
                              ProgressStepState.current =>
                                AppTextStyles.font14Bold,
                              ProgressStepState.upcoming =>
                                AppTextStyles.font14Regular.copyWith(
                                  color: AppColors.textMuted,
                                ),
                              _ => AppTextStyles.font14SemiBold,
                            },
                          ),
                          if (step.note case final note?) ...[
                            hSpace(4),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 10.w,
                                vertical: 6.h,
                              ),
                              decoration: BoxDecoration(
                                color: step.state == ProgressStepState.failed
                                    ? AppColors.redLight
                                    : AppColors.goldLight,
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                              child: Text(
                                t(note, step.noteArgs),
                                style: AppTextStyles.font12SemiBold.copyWith(
                                  color: step.state == ProgressStepState.failed
                                      ? AppColors.redText
                                      : AppColors.goldDark,
                                ),
                              ),
                            ),
                          ],
                        ],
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
}

class _Dot extends StatelessWidget {
  const _Dot({required this.state, required this.number});

  final ProgressStepState state;
  final int number;

  @override
  Widget build(BuildContext context) {
    final digit = number.toLocalizedDigits(context.locale.languageCode);
    final (Color bg, Color fg, Widget child) = switch (state) {
      ProgressStepState.done => (
        AppColors.successGreen,
        AppColors.white,
        Icon(Icons.check_rounded, size: 16.r, color: AppColors.white),
      ),
      ProgressStepState.failed => (
        AppColors.redText,
        AppColors.white,
        Icon(Icons.close_rounded, size: 16.r, color: AppColors.white),
      ),
      ProgressStepState.current => (
        AppColors.accentGold,
        AppColors.brandNavy,
        Text(
          digit,
          style: AppTextStyles.font12Bold.copyWith(color: AppColors.brandNavy),
        ),
      ),
      ProgressStepState.upcoming => (
        AppColors.lightSurface,
        AppColors.textMuted,
        Text(
          digit,
          style: AppTextStyles.font12Bold.copyWith(color: AppColors.textMuted),
        ),
      ),
    };
    return Container(
      width: 26.r,
      height: 26.r,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: state == ProgressStepState.current
            ? Border.all(color: fg.withValues(alpha: 0.25), width: 3)
            : null,
      ),
      child: child,
    );
  }
}
