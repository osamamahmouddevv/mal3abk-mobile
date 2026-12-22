import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/app_badge_widget.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_card_widget.dart';
import '../../../../core/widgets/custom_dialog_widget.dart';
import '../../data/models/match_details_model.dart';
import '../../data/models/match_model.dart';
import '../cubit/match_result_cubit.dart';
import '../cubit/match_result_state.dart';
import 'external_venue_contact_widget.dart';
import '../../../../core/styles/app_icons.dart';

/// The pitch outside Mal3abk for a match: how to reach it and whether it is
/// booked. Any member of either team can mark it booked after calling.
class MatchVenueCardWidget extends StatelessWidget {
  const MatchVenueCardWidget({required this.details, super.key});

  final MatchDetailsModel details;

  @override
  Widget build(BuildContext context) {
    String t(String key) => 'matches.venue.$key'.tr(context: context);
    final match = details.match;
    final venue = match.externalVenue;
    final myTeamId = details.myTeam?.id;
    final canUpdate = myTeamId != null && match.status == MatchModel.scheduled;
    final booked = match.isVenueBooked;

    void update(bool book) {
      final cubit = context.read<MatchResultCubit>();
      final navigator = Navigator.of(context, rootNavigator: true);
      CustomDialogWidget.show<void>(
        context: context,
        title: t(book ? 'confirm_booked_title' : 'confirm_reopen_title'),
        description: t(book ? 'confirm_booked_desc' : 'confirm_reopen_desc'),
        primaryActionText: t(book ? 'mark_booked' : 'mark_reopened'),
        secondaryActionText: 'common.cancel'.tr(context: context),
        isDestructive: !book,
        onPrimaryAction: () {
          navigator.pop();
          HapticFeedback.lightImpact();
          cubit.setVenueBooked(match.id, teamId: myTeamId!, booked: book);
        },
        onSecondaryAction: navigator.pop,
      );
    }

    return CustomCardWidget(
      borderRadius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                AppIcons.placeRounded,
                color: AppColors.brandRed,
                size: 22.r,
              ),
              vSpace(8),
              Expanded(
                child: Text(
                  match.venueName ?? t('outside_short'),
                  style: AppTextStyles.font15Bold,
                ),
              ),
              AppBadgeWidget(
                text: t(booked ? 'status_booked' : 'status_pending'),
                type: booked ? AppBadgeType.success : AppBadgeType.warning,
              ),
            ],
          ),
          hSpace(6),
          Text(
            t(booked ? 'booked_note' : 'pending_note'),
            style: AppTextStyles.font12Regular,
          ),
          if (venue != null) ...[
            hSpace(12),
            ExternalVenueContactWidget(venue: venue),
          ],
          if (canUpdate)
            BlocBuilder<MatchResultCubit, MatchResultState>(
              builder: (context, state) => Padding(
                padding: EdgeInsets.only(top: 10.h),
                child: booked
                    ? CustomButton(
                        text: t('mark_reopened'),
                        type: CustomButtonType.ghost,
                        height: 40.h,
                        isLoading: state is MatchResultLoading,
                        onTap: () => update(false),
                      )
                    : CustomButton(
                        text: t('mark_booked'),
                        height: 46.h,
                        borderRadius: 12,
                        isLoading: state is MatchResultLoading,
                        icon: Icon(AppIcons.checkCircleRounded, size: 18.r),
                        textStyle: AppTextStyles.font15Bold.copyWith(
                          color: AppColors.white,
                        ),
                        onTap: () => update(true),
                      ),
              ),
            ),
        ],
      ),
    );
  }
}
