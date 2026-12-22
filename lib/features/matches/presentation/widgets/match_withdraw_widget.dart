import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/app_top_snack_bar.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_text_form_field.dart';
import '../../data/models/match_details_model.dart';
import '../cubit/cancel_match_cubit.dart';
import '../cubit/cancel_match_state.dart';
import '../../../../core/styles/app_icons.dart';

/// A captain can still withdraw the team after both sides agreed, until
/// kick-off. Within three hours of it the withdrawal counts against the team,
/// and the sheet says so before they confirm.
class MatchWithdrawWidget extends StatelessWidget {
  const MatchWithdrawWidget({
    required this.details,
    required this.onWithdrawn,
    super.key,
  });

  static const int minReasonLength = 3;

  final MatchDetailsModel details;
  final VoidCallback onWithdrawn;

  @override
  Widget build(BuildContext context) {
    String t(String key) => 'matches.deadline.$key'.tr(context: context);
    return BlocListener<CancelMatchCubit, CancelMatchState>(
      listener: (context, state) {
        switch (state) {
          case CancelMatchSuccess():
            HapticFeedback.mediumImpact();
            AppTopSnackBar.showSuccess(context, t('withdrawn'));
            onWithdrawn();
          case CancelMatchError(:final message):
            HapticFeedback.heavyImpact();
            AppTopSnackBar.showError(context, message.tr(context: context));
          default:
            break;
        }
      },
      child: CustomButton(
        text: t('withdraw'),
        type: CustomButtonType.outline,
        height: 46.h,
        borderRadius: 14,
        borderColor: AppColors.redBorder,
        icon: Icon(
          AppIcons.logoutRounded,
          size: 18.r,
          color: AppColors.redText,
        ),
        textStyle: AppTextStyles.font14SemiBold.copyWith(
          color: AppColors.redText,
        ),
        onTap: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => BlocProvider.value(
            value: context.read<CancelMatchCubit>(),
            child: _WithdrawSheet(details: details),
          ),
        ),
      ),
    );
  }
}

class _WithdrawSheet extends HookWidget {
  const _WithdrawSheet({required this.details});

  final MatchDetailsModel details;

  @override
  Widget build(BuildContext context) {
    String t(String key) => 'matches.deadline.$key'.tr(context: context);
    final reason = useTextEditingController();
    useListenable(reason);
    final late = details.match.isLateToWithdraw(DateTime.now().toUtc());
    final ready =
        reason.text.trim().length >= MatchWithdrawWidget.minReasonLength;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16.w, 18.h, 16.w, 12.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(t('withdraw_title'), style: AppTextStyles.font18Bold),
                hSpace(6),
                Text(t('withdraw_body'), style: AppTextStyles.font13Regular),
                if (late) ...[
                  hSpace(10),
                  Container(
                    padding: EdgeInsets.all(10.r),
                    decoration: BoxDecoration(
                      color: AppColors.redLight,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Text(
                      t('withdraw_late_warning'),
                      style: AppTextStyles.font12SemiBold.copyWith(
                        color: AppColors.redText,
                      ),
                    ),
                  ),
                ],
                hSpace(12),
                CustomTextFormField(
                  controller: reason,
                  labelText: t('withdraw_reason'),
                  hintText: t('withdraw_reason_hint'),
                  minLines: 2,
                  maxLines: 4,
                ),
                hSpace(16),
                BlocBuilder<CancelMatchCubit, CancelMatchState>(
                  builder: (context, state) => CustomButton(
                    text: t('withdraw_confirm'),
                    height: 50.h,
                    borderRadius: 12,
                    backgroundColor: AppColors.brandRed,
                    enabled: ready && state is! CancelMatchLoading,
                    isLoading: state is CancelMatchLoading,
                    textStyle: AppTextStyles.font16Bold.copyWith(
                      color: AppColors.white,
                    ),
                    onTap: () {
                      context.read<CancelMatchCubit>().cancel(
                        details.match.id,
                        teamId: details.myTeam!.id,
                        reason: reason.text.trim(),
                      );
                      Navigator.of(context).pop();
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
