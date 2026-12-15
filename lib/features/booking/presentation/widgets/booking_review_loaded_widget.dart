import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_shadows.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/app_top_snack_bar.dart';
import '../../../../core/widgets/bottom_action_bar_widget.dart';
import '../../../../core/widgets/custom_app_bar_widget.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../explore/presentation/cubit/pitch_booking_cubit.dart';
import '../../../explore/presentation/cubit/pitch_booking_state.dart';
import 'booking_review_body_widget.dart';

class BookingReviewLoadedWidget extends StatelessWidget {
  const BookingReviewLoadedWidget({
    required this.state,
    required this.agreedToPolicy,
    required this.onAgreedChanged,
    required this.bookingForTeam,
    required this.onBookingForTeamChanged,
    required this.showTeamOption,
    required this.teamBookingEnabled,
    super.key,
  });

  final PitchBookingLoaded state;
  final bool agreedToPolicy;
  final ValueChanged<bool> onAgreedChanged;
  final bool bookingForTeam;
  final ValueChanged<bool>? onBookingForTeamChanged;
  final bool showTeamOption;
  final bool teamBookingEnabled;

  @override
  Widget build(BuildContext context) {
    final isReady =
        agreedToPolicy &&
        state.quote != null &&
        state.selectedSlot != null &&
        !state.selectedSlotTaken;

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: CustomAppBarWidget(
        title: 'booking.review_title'.tr(context: context),
      ),
      bottomNavigationBar: BottomActionBarWidget(
        child: CustomButton(
          text: 'booking.submit_request'.tr(context: context),
          height: 52.h,
          borderRadius: 16,
          isLoading: state.isBooking,
          enabled: isReady,
          backgroundColor: isReady ? AppColors.brandRed : AppColors.border,
          boxShadow: isReady ? AppShadows.redGlow : null,
          textStyle: AppTextStyles.font16Bold.copyWith(
            color: isReady ? AppColors.white : AppColors.mapLabel,
          ),
          onTap: () {
            if (!agreedToPolicy) {
              AppTopSnackBar.showError(
                context,
                'booking.agree_policy_required'.tr(context: context),
              );
              return;
            }
            HapticFeedback.lightImpact();
            context.read<PitchBookingCubit>().createBookingHold(
              bookForTeam: bookingForTeam,
            );
          },
        ),
      ),
      body: BookingReviewBodyWidget(
        state: state,
        agreedToPolicy: agreedToPolicy,
        onAgreedChanged: onAgreedChanged,
        bookingForTeam: bookingForTeam,
        onBookingForTeamChanged: onBookingForTeamChanged,
        showTeamOption: showTeamOption,
        teamBookingEnabled: teamBookingEnabled,
      ),
    );
  }
}
