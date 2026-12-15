import 'package:flutter/material.dart';

import '../../../../core/utils/cairo_time.dart';
import '../../../../core/widgets/hold_countdown_builder.dart';
import '../../data/models/create_booking_response_model.dart';
import '../widgets/deposit_instructions_content_widget.dart';

class DepositInstructionsScreen extends StatelessWidget {
  const DepositInstructionsScreen({required this.booking, super.key});

  final CreateBookingResponseModel booking;

  @override
  Widget build(BuildContext context) {
    return HoldCountdownBuilder(
      expiresAtUtc: CairoTime.parseUtc(booking.holdExpiresAtUtc),
      builder: (context, remaining) => DepositInstructionsContentWidget(
        booking: booking,
        remaining: remaining,
      ),
    );
  }
}
