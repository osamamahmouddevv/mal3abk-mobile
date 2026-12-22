import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_icons.dart';
import '../../../../core/widgets/fade_slide_in_widget.dart';
import '../../../../core/widgets/icon_note_widget.dart';
import '../../../explore/presentation/cubit/pitch_booking_state.dart';
import 'booking_policy_agreement_card_widget.dart';
import 'booking_review_pitch_card_widget.dart';
import 'booking_review_quote_section_widget.dart';
import 'booking_type_selector_widget.dart';
import 'slot_taken_banner_widget.dart';

class BookingReviewBodyWidget extends StatelessWidget {
  const BookingReviewBodyWidget({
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
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 16.h),
      children: staggeredEntrance([
        if (showTeamOption)
          BookingTypeSelectorWidget(
            bookingForTeam: bookingForTeam,
            onChanged: onBookingForTeamChanged ?? (_) {},
            teamBookingEnabled: teamBookingEnabled,
          ),
        if (state.selectedSlotTaken) ...[
          const SlotTakenBannerWidget(),
          hSpace(12),
        ],
        BookingReviewPitchCardWidget(
          pitch: state.currentPitch,
          slot: state.selectedSlot,
          bookingForTeam: bookingForTeam,
        ),
        hSpace(14),
        BookingReviewQuoteSectionWidget(
          quote: state.quote,
          quoteError: state.quoteError,
          isQuoting: state.isQuoting,
          slot: state.selectedSlot,
        ),
        hSpace(14),
        IconNoteWidget(
          icon: AppIcons.clock,
          iconColor: AppColors.goldDark,
          text: 'booking.hold_notice'.tr(context: context),
        ),
        hSpace(14),
        BookingPolicyAgreementCardWidget(
          agreedToPolicy: agreedToPolicy,
          onChanged: onAgreedChanged,
        ),
      ]),
    );
  }
}
