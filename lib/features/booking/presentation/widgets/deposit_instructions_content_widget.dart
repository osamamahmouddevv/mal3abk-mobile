import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/styles/app_colors.dart';
import '../../../../core/widgets/custom_app_bar_widget.dart';
import '../../../../core/widgets/secure_screen_widget.dart';
import '../../data/models/create_booking_response_model.dart';
import 'deposit_instructions_bottom_bar_widget.dart';
import 'deposit_instructions_body_widget.dart';

class DepositInstructionsContentWidget extends StatelessWidget {
  const DepositInstructionsContentWidget({
    required this.booking,
    required this.remaining,
    super.key,
  });

  final CreateBookingResponseModel booking;
  final Duration remaining;

  @override
  Widget build(BuildContext context) {
    final isExpired = remaining == Duration.zero;

    return SecureScreenWidget(
      child: Scaffold(
        backgroundColor: AppColors.pageBackground,
        appBar: CustomAppBarWidget(
          title: 'booking.deposit.title'.tr(context: context),
        ),
        bottomNavigationBar: DepositInstructionsBottomBarWidget(
          bookingId: booking.bookingId,
          isExpired: isExpired,
        ),
        body: DepositInstructionsBodyWidget(booking: booking),
      ),
    );
  }
}
