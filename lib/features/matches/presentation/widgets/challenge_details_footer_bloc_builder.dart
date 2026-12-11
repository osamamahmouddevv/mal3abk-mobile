import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/routes/routes.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/app_top_snack_bar.dart';
import '../../../../core/widgets/bottom_action_bar_widget.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_dialog_widget.dart';
import '../../data/models/challenge_details_model.dart';
import '../../data/models/team_challenge_model.dart';
import '../cubit/cancel_match_cubit.dart';
import '../cubit/cancel_match_state.dart';
import '../cubit/challenge_details_cubit.dart';
import '../cubit/challenge_details_state.dart';
import 'challenge_response_actions_bloc_builder.dart';

class ChallengeDetailsFooterBlocBuilder extends StatelessWidget {
  const ChallengeDetailsFooterBlocBuilder({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChallengeDetailsCubit, ChallengeDetailsState>(
      builder: (context, state) {
        if (state is! ChallengeDetailsSuccess) return const SizedBox.shrink();
        final details = state.details;
        if (details.canRespond || details.canCancel) {
          return BottomActionBarWidget(
            child: ChallengeResponseActionsBlocBuilder(details: details),
          );
        }
        final matchId = details.challenge.matchId;
        if (matchId == null) return const SizedBox.shrink();
        if (details.challenge.status == ChallengeStatus.accepted &&
            details.myTeam?.isLeader == true) {
          return BottomActionBarWidget(
            child: _ScheduledMatchActions(details: details, matchId: matchId),
          );
        }
        return BottomActionBarWidget(
          child: CustomButton(
            text: 'matches.challenge.view_match'.tr(context: context),
            height: 52.h,
            borderRadius: 16,
            textStyle: AppTextStyles.font16Bold.copyWith(
              color: AppColors.white,
            ),
            onTap: () => Navigator.of(
              context,
            ).pushNamed(AppRoutes.matchDetails, arguments: matchId),
          ),
        );
      },
    );
  }
}

class _ScheduledMatchActions extends StatelessWidget {
  const _ScheduledMatchActions({required this.details, required this.matchId});

  final ChallengeDetailsModel details;
  final String matchId;

  @override
  Widget build(BuildContext context) {
    final teamId = details.myTeam!.id;
    final cubit = context.read<CancelMatchCubit>();
    String t(String key) => 'matches.challenge.$key'.tr(context: context);

    void confirmCancel() {
      final navigator = Navigator.of(context, rootNavigator: true);
      CustomDialogWidget.show<void>(
        context: context,
        title: t('cancel_match_confirm_title'),
        description: t('cancel_match_confirm_desc'),
        primaryActionText: t('cancel_match'),
        secondaryActionText: 'common.cancel'.tr(context: context),
        isDestructive: true,
        onPrimaryAction: () {
          navigator.pop();
          cubit.cancel(
            matchId,
            teamId: teamId,
            reason: t('cancel_match_reason'),
          );
        },
        onSecondaryAction: navigator.pop,
      );
    }

    return BlocConsumer<CancelMatchCubit, CancelMatchState>(
      listener: (context, state) {
        switch (state) {
          case CancelMatchSuccess():
            AppTopSnackBar.showSuccess(context, t('cancel_match_done'));
            Navigator.of(context).pop(true);
          case CancelMatchError(:final message):
            AppTopSnackBar.showError(context, message.tr(context: context));
          default:
            break;
        }
      },
      builder: (context, state) {
        final busy = state is CancelMatchLoading;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CustomButton(
              text: 'matches.challenge.view_match'.tr(context: context),
              height: 52.h,
              borderRadius: 16,
              textStyle: AppTextStyles.font16Bold.copyWith(
                color: AppColors.white,
              ),
              onTap: () => Navigator.of(
                context,
              ).pushNamed(AppRoutes.matchDetails, arguments: matchId),
            ),
            SizedBox(height: 8.h),
            CustomButton(
              text: t('cancel_match'),
              type: CustomButtonType.outline,
              height: 46.h,
              borderRadius: 14,
              borderColor: AppColors.redBorder,
              enabled: !busy,
              isLoading: busy,
              textStyle: AppTextStyles.font14SemiBold.copyWith(
                color: AppColors.redText,
              ),
              onTap: confirmCancel,
            ),
          ],
        );
      },
    );
  }
}
