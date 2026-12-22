import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/custom_card_widget.dart';
import '../../data/models/captaincy_offer_model.dart';
import '../../data/models/team_profile_model.dart';
import '../cubit/team_action_cubit.dart';
import '../../../../core/styles/app_icons.dart';

/// Animated, inline hand-over card matching the design's captaincy offer state.
class CaptaincyOfferBannerWidget extends StatelessWidget {
  const CaptaincyOfferBannerWidget({
    required this.teamId,
    required this.offer,
    required this.profile,
    super.key,
  });

  final String teamId;
  final CaptaincyOfferModel offer;
  final TeamProfileModel profile;

  @override
  Widget build(BuildContext context) {
    final isSender = profile.isCaptain;
    final otherPlayerId = isSender ? offer.toPlayerId : offer.fromPlayerId;
    final memberName = profile.roster
        .where((member) => member.playerId == otherPlayerId)
        .map((member) => member.playerName)
        .firstOrNull;
    final title = isSender
        ? 'teams.captaincy.waiting_title'.tr(context: context)
        : 'teams.captaincy.received_title'.tr(context: context);
    final description = isSender
        ? 'teams.captaincy.waiting_description'.tr(
            context: context,
            args: [memberName ?? ''],
          )
        : 'teams.captaincy.received_description'.tr(
            context: context,
            args: [memberName ?? ''],
          );

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.94, end: 1),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) => Transform.scale(
        scale: scale,
        alignment: AlignmentDirectional.topCenter,
        child: child,
      ),
      child: CustomCardWidget(
        backgroundColor: AppColors.goldLight,
        borderColor: AppColors.goldBorder,
        borderRadius: 18,
        padding: EdgeInsets.all(14.w),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.9, end: 1.08),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeInOut,
              builder: (context, pulse, _) => Transform.scale(
                scale: pulse,
                child: Container(
                  width: 42.r,
                  height: 42.r,
                  decoration: const BoxDecoration(
                    color: AppColors.accentGold,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    AppIcons.swapHorizRounded,
                    color: AppColors.brandNavy,
                  ),
                ),
              ),
            ),
            vSpace(12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(title, style: AppTextStyles.font16Bold),
                  hSpace(4),
                  Text(description, style: AppTextStyles.font13Regular),
                  hSpace(10),
                  if (isSender)
                    OutlinedButton(
                      onPressed: () => context
                          .read<TeamActionCubit>()
                          .cancelCaptaincyOffer(teamId, offer.id),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.redText,
                        side: const BorderSide(color: AppColors.redBorder),
                      ),
                      child: Text(
                        'teams.captaincy.cancel'.tr(context: context),
                      ),
                    )
                  else
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => context
                                .read<TeamActionCubit>()
                                .respondCaptaincyOffer(teamId, offer.id, false),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.redText,
                              side: const BorderSide(
                                color: AppColors.redBorder,
                              ),
                            ),
                            child: Text(
                              'teams.captaincy.decline'.tr(context: context),
                            ),
                          ),
                        ),
                        vSpace(8),
                        Expanded(
                          child: FilledButton(
                            onPressed: () => context
                                .read<TeamActionCubit>()
                                .respondCaptaincyOffer(teamId, offer.id, true),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.brandNavy,
                              foregroundColor: AppColors.white,
                            ),
                            child: Text(
                              'teams.captaincy.accept'.tr(context: context),
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
