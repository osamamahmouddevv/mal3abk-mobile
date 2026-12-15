import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/routes/routes.dart';
import '../../../../core/widgets/app_top_snack_bar.dart';
import '../../../explore/presentation/widgets/slot_taken_listener_widget.dart';
import '../../../explore/presentation/cubit/pitch_booking_cubit.dart';
import '../../../explore/presentation/cubit/pitch_booking_state.dart';
import 'booking_review_error_widget.dart';
import 'booking_review_loaded_widget.dart';
import 'booking_review_loading_widget.dart';

class BookingReviewBlocBuilder extends StatelessWidget {
  const BookingReviewBlocBuilder({
    required this.agreedToPolicy,
    required this.onAgreedChanged,
    this.bookingForTeam = false,
    this.onBookingForTeamChanged,
    this.showTeamOption = false,
    this.teamBookingEnabled = true,
    super.key,
  });

  /// A guest who browsed without signing in gets this when booking.
  static const String unauthorizedKey = 'errors.unauthorized';

  final bool agreedToPolicy;
  final ValueChanged<bool> onAgreedChanged;
  final bool bookingForTeam;
  final ValueChanged<bool>? onBookingForTeamChanged;
  final bool showTeamOption;
  final bool teamBookingEnabled;

  @override
  Widget build(BuildContext context) {
    // Someone else took the slot: keep the review visible so the player sees
    // why submission is blocked and can go back deliberately.
    return SlotTakenListenerWidget(
      child: BlocConsumer<PitchBookingCubit, PitchBookingState>(
        listener: (context, state) {
          switch (state) {
            case PitchBookingLoaded(
              :final bookingError,
              :final createdBooking,
              :final currentPitch,
            ):
              if (bookingError == unauthorizedKey) {
                AppTopSnackBar.showError(
                  context,
                  'booking.sign_in_to_book'.tr(context: context),
                );
                Navigator.of(context).pushNamed(AppRoutes.login);
              } else if (bookingError case final error?) {
                HapticFeedback.heavyImpact();
                AppTopSnackBar.showError(context, error.tr(context: context));
              } else if (createdBooking case final booking?) {
                HapticFeedback.mediumImpact();
                final bookingWithPitch = booking.copyWith(
                  pitchName: currentPitch?.name,
                );
                Navigator.of(context).pushReplacementNamed(
                  AppRoutes.depositInstructions,
                  arguments: bookingWithPitch,
                );
              }
            case PitchBookingInitial() || PitchBookingLoading():
            case PitchBookingError():
              return;
          }
        },
        builder: (context, state) => switch (state) {
          final PitchBookingLoaded loaded => BookingReviewLoadedWidget(
            state: loaded,
            agreedToPolicy: agreedToPolicy,
            onAgreedChanged: onAgreedChanged,
            bookingForTeam: bookingForTeam,
            onBookingForTeamChanged: onBookingForTeamChanged,
            showTeamOption: showTeamOption,
            teamBookingEnabled: teamBookingEnabled,
          ),
          PitchBookingError(:final message) => BookingReviewErrorWidget(
            message: message,
          ),
          PitchBookingInitial() ||
          PitchBookingLoading() => const BookingReviewLoadingWidget(),
        },
      ),
    );
  }
}
