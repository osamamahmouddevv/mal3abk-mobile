import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/network/api_result.dart';
import '../../../../core/styles/app_colors.dart';
import '../cubit/challenge_details_cubit.dart';
import '../../../../core/styles/app_icons.dart';

class DepositCommitmentReportButton extends StatelessWidget {
  const DepositCommitmentReportButton({
    required this.challengeId,
    required this.reporterTeamId,
    required this.challengerTeamId,
    required this.challengedTeamId,
    super.key,
  });

  final String challengeId;
  final String reporterTeamId;
  final String challengerTeamId;
  final String challengedTeamId;

  @override
  Widget build(BuildContext context) {
    final reportedTeamId = reporterTeamId == challengerTeamId
        ? challengedTeamId
        : challengerTeamId;

    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.redText,
        side: const BorderSide(color: AppColors.redBorder),
        padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 14.w),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14.r),
        ),
      ),
      icon: const Icon(AppIcons.flagOutlined),
      label: Text('matches.challenge.report_deposit_issue'.tr()),
      onPressed: () => _showReportDialog(context, reportedTeamId),
    );
  }

  Future<void> _showReportDialog(
    BuildContext context,
    String reportedTeamId,
  ) async {
    final controller = TextEditingController();
    var isSubmitting = false;
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('matches.challenge.report_deposit_title'.tr()),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('matches.challenge.report_deposit_notice'.tr()),
              SizedBox(height: 12.h),
              TextField(
                controller: controller,
                minLines: 3,
                maxLines: 5,
                maxLength: 1000,
                onChanged: (_) => setDialogState(() {}),
                decoration: InputDecoration(
                  hintText: 'matches.challenge.report_deposit_hint'.tr(),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: isSubmitting
                  ? null
                  : () => Navigator.of(dialogContext).pop(false),
              child: Text('common.cancel'.tr()),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.brandRed,
              ),
              onPressed: isSubmitting || controller.text.trim().length < 10
                  ? null
                  : () async {
                      setDialogState(() => isSubmitting = true);
                      final submit = await context
                          .read<ChallengeDetailsCubit>()
                          .reportDepositCommitmentIssue(
                            reporterTeamId: reporterTeamId,
                            reportedTeamId: reportedTeamId,
                            challengeId: challengeId,
                            description: controller.text.trim(),
                          );
                      final failure = submit.maybeWhen<String?>(
                        success: (_) => null,
                        failure: (value) => value.message,
                        orElse: () => null,
                      );
                      if (!dialogContext.mounted) return;
                      if (failure == null) {
                        Navigator.of(dialogContext).pop(true);
                      } else {
                        setDialogState(() => isSubmitting = false);
                        await showDialog<void>(
                          context: dialogContext,
                          builder: (context) => AlertDialog(
                            icon: const Icon(
                              AppIcons.errorOutline,
                              color: AppColors.brandRed,
                            ),
                            content: Text(failure),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(),
                                child: Text('common.ok'.tr()),
                              ),
                            ],
                          ),
                        );
                      }
                    },
              child: isSubmitting
                  ? SizedBox(
                      width: 18.w,
                      height: 18.w,
                      child: const CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text('matches.challenge.send_report'.tr()),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
    if (result == true && context.mounted) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          icon: const Icon(
            AppIcons.checkCircleOutline,
            color: AppColors.successGreen,
          ),
          title: Text('matches.challenge.report_sent_title'.tr()),
          content: Text('matches.challenge.report_sent_notice'.tr()),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('common.ok'.tr()),
            ),
          ],
        ),
      );
    }
  }
}
