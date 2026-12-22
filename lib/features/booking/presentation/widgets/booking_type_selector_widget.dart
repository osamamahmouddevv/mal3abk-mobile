import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import 'booking_type_choice_widget.dart';
import '../../../../core/styles/app_icons.dart';

class BookingTypeSelectorWidget extends StatelessWidget {
  const BookingTypeSelectorWidget({
    required this.bookingForTeam,
    required this.onChanged,
    this.teamBookingEnabled = true,
    super.key,
  });

  final bool bookingForTeam;
  final ValueChanged<bool> onChanged;
  final bool teamBookingEnabled;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'booking.booking_type_title'.tr(context: context),
          style: AppTextStyles.font14Bold,
        ),
        hSpace(8),
        Row(
          children: [
            Expanded(
              child: BookingTypeChoiceWidget(
                label: 'booking.individual_booking'.tr(context: context),
                selected: !bookingForTeam,
                icon: AppIcons.personOutlineRounded,
                onTap: () => onChanged(false),
              ),
            ),
            vSpace(8),
            Expanded(
              child: BookingTypeChoiceWidget(
                label: 'booking.team_booking'.tr(context: context),
                selected: bookingForTeam,
                enabled: teamBookingEnabled,
                icon: AppIcons.groups2Outlined,
                onTap: () => onChanged(true),
              ),
            ),
          ],
        ),
        hSpace(6),
        Text(
          (teamBookingEnabled
                  ? 'booking.booking_type_hint'
                  : 'booking.team_booking_unavailable_hint')
              .tr(context: context),
          style: AppTextStyles.font12Regular.copyWith(
            color: AppColors.textBody,
          ),
        ),
        hSpace(14),
      ],
    );
  }
}
