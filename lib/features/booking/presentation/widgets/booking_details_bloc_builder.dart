import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/utils/media_url.dart';
import '../../../../core/widgets/alert_banner_widget.dart';
import '../../../../core/widgets/custom_state_widget.dart';
import '../../../../core/widgets/app_top_snack_bar.dart';
import '../../data/models/booking_status.dart';
import '../cubit/booking_details_cubit.dart';
import '../cubit/booking_details_state.dart';
import '../../../explore/presentation/screens/photo_gallery_screen.dart';
import 'booking_details_skeleton_widget.dart';
import 'booking_pass_actions_widget.dart';
import 'booking_pass_hero_widget.dart';
import 'booking_pass_payment_card_widget.dart';
import 'booking_pass_qr_card_widget.dart';
import 'booking_pass_timeline_widget.dart';
import 'booking_policy_card_widget.dart';
import 'booking_rejected_state_widgets.dart';
import '../../../../core/animations/ball_refresh_indicator.dart';
import '../../../../core/styles/app_icons.dart';

class BookingDetailsBlocBuilder extends StatelessWidget {
  const BookingDetailsBlocBuilder({required this.bookingId, super.key});

  final String bookingId;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<BookingDetailsCubit>();

    Future<void> openUploadedReceipt() async {
      final result = await cubit.getLatestProofDownloadUrl(bookingId);
      if (!context.mounted) return;
      String? downloadUrl;
      String? failureMessage;
      result.map(
        success: (value) => downloadUrl = value.data,
        failure: (value) => failureMessage = value.failure.message,
      );
      if (failureMessage != null || downloadUrl == null) {
        AppTopSnackBar.showError(
          context,
          (failureMessage ?? 'booking.details.receipt_unavailable').tr(
            context: context,
          ),
        );
        return;
      }
      final resolvedUrl = MediaUrl.resolve(downloadUrl);
      if (resolvedUrl == null || resolvedUrl.isEmpty) {
        AppTopSnackBar.showError(
          context,
          'booking.details.receipt_unavailable'.tr(context: context),
        );
        return;
      }
      await Navigator.of(context).pushNamed<int>(
        AppRoutes.photoGallery,
        arguments: PhotoGalleryArgs(photos: [resolvedUrl]),
      );
    }

    return BlocBuilder<BookingDetailsCubit, BookingDetailsState>(
      builder: (context, state) => switch (state) {
        BookingDetailsSuccess(:final booking) => BallRefreshIndicator(
          onRefresh: () => cubit.load(bookingId),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: EdgeInsets.all(16.r),
            children: [
              BookingPassHeroWidget(booking: booking),
              if (booking.status.hasPass &&
                  booking.endAt.isBefore(DateTime.now().toUtc())) ...[
                hSpace(12),
                FilledButton.icon(
                  onPressed: () => Navigator.of(context).pushNamed(
                    AppRoutes.submitVenueReview,
                    arguments: <String, String>{
                      'venueId': booking.venueId,
                      'bookingId': booking.id,
                      'venueName':
                          booking.venue?.name ??
                          'common.venue'.tr(context: context),
                    },
                  ),
                  icon: const Icon(AppIcons.starBorder),
                  label: Text('reviews.submit.title'.tr(context: context)),
                ),
              ],
              hSpace(12),
              if (booking.status.hasPass) ...[
                BookingPassQrCardWidget(reference: booking.reference),
                hSpace(12),
              ] else if (booking.status == BookingStatus.rejected) ...[
                BookingRejectedBannerWidget(booking: booking),
                hSpace(12),
              ] else if (booking.status.isAwaitingVenue) ...[
                AlertBannerWidget(
                  message: 'booking.pass.awaiting_venue'.tr(context: context),
                ),
                hSpace(12),
              ],
              BookingPassActionsWidget(booking: booking),
              hSpace(12),
              BookingPassPaymentCardWidget(
                booking: booking,
                onViewReceipt:
                    booking.proofs.isEmpty ||
                        booking.status == BookingStatus.rejected
                    ? null
                    : openUploadedReceipt,
              ),
              hSpace(12),
              if (booking.status == BookingStatus.rejected &&
                  booking.proofs.isNotEmpty) ...[
                BookingRejectedReceiptCardWidget(
                  booking: booking,
                  onTap: openUploadedReceipt,
                ),
                hSpace(12),
              ],
              BookingPolicyCardWidget(
                policy: booking.cancellationPolicySummary,
              ),
              if (booking.statusHistory.isNotEmpty) ...[
                hSpace(12),
                BookingPassTimelineWidget(booking: booking),
              ],
            ],
          ),
        ),
        BookingDetailsError(:final message) => CustomStateWidget(
          title: message.tr(context: context),
          description: '',
          actionText: 'common.retry'.tr(context: context),
          onActionTap: () => cubit.load(bookingId),
        ),
        _ => const BookingDetailsSkeletonWidget(),
      },
    );
  }
}
