import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/alert_banner_widget.dart';
import '../../../../core/widgets/app_top_snack_bar.dart';
import '../../../../core/widgets/custom_app_bar_widget.dart';
import '../../../../core/widgets/custom_state_widget.dart';
import '../../../../core/widgets/plain_note_box_widget.dart';
import '../cubit/cancel_booking_cubit.dart';
import '../cubit/cancel_booking_state.dart';
import 'cancel_booking_skeleton_widget.dart';
import 'cancel_booking_venue_card_widget.dart';
import 'cancel_footer_widget.dart';
import 'cancel_refund_box_widget.dart';

class CancelBookingBlocConsumer extends HookWidget {
  const CancelBookingBlocConsumer({required this.bookingId, super.key});

  static const List<String> reasonKeys = [
    'reason_time',
    'reason_players',
    'reason_weather',
    'reason_other',
  ];

  final String bookingId;

  @override
  Widget build(BuildContext context) {
    final reason = useState<String?>(null);
    final now = useState(DateTime.now().toUtc());
    final cubit = context.read<CancelBookingCubit>();
    useEffect(() {
      final timer = Timer.periodic(const Duration(seconds: 15), (_) {
        now.value = DateTime.now().toUtc();
      });
      return timer.cancel;
    }, const []);

    return BlocConsumer<CancelBookingCubit, CancelBookingState>(
      listener: (context, state) {
        switch (state) {
          case CancelBookingCancelled():
            HapticFeedback.mediumImpact();
            AppTopSnackBar.showSuccess(
              context,
              'booking.cancel.done'.tr(context: context),
            );
            Navigator.of(context).pop(true);
          case CancelBookingReady(:final failure?):
            HapticFeedback.heavyImpact();
            AppTopSnackBar.showError(context, failure.tr(context: context));
          default:
            break;
        }
      },
      builder: (context, state) {
        final ready = state is CancelBookingReady ? state : null;
        final deadline = ready?.preview.cancellationDeadlineUtc?.toUtc();
        final refundWindowPassed =
            deadline != null && deadline.isBefore(now.value);
        final canCancel =
            (ready?.preview.canCancel ?? false) && !refundWindowPassed;
        return Scaffold(
          backgroundColor: AppColors.pageBackground,
          appBar: CustomAppBarWidget(
            title: 'booking.cancel_booking_title'.tr(context: context),
          ),
          bottomNavigationBar: ready == null
              ? null
              : CancelFooterWidget(
                  canConfirm:
                      canCancel && reason.value != null && !ready.submitting,
                  onConfirm: () {
                    if (!canCancel || reason.value == null) return;
                    cubit.cancel(
                      bookingId,
                      reason: 'booking.cancel.${reason.value}'.tr(
                        context: context,
                      ),
                    );
                  },
                ),
          body: switch (state) {
            CancelBookingReady(:final preview) => ListView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.all(16.r),
              children: [
                if (cubit.bookingDetail case final booking?) ...[
                  CancelBookingVenueCardWidget(booking: booking),
                  hSpace(12),
                ],
                if (!preview.canCancel && !refundWindowPassed) ...[
                  AlertBannerWidget(
                    type: AlertBannerType.error,
                    message: 'booking.cancel.not_allowed'.tr(context: context),
                  ),
                  hSpace(12),
                ],
                CancelRefundBoxWidget(
                  preview: preview,
                  booking: cubit.bookingDetail,
                ),
                hSpace(18),
                Text(
                  '${'booking.cancel.reason_label'.tr(context: context)} *',
                  style: AppTextStyles.font15Bold,
                ),
                hSpace(10),
                Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: [
                    for (final key in reasonKeys)
                      _CancelReasonChip(
                        title: 'booking.cancel.$key'.tr(context: context),
                        isSelected: reason.value == key,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          reason.value = key;
                        },
                      ),
                  ],
                ),
                hSpace(6),
                PlainNoteBoxWidget(
                  text: 'booking.cancel.note'.tr(context: context),
                ),
              ],
            ),
            CancelBookingError(:final message) => CustomStateWidget(
              title: message.tr(context: context),
              description: '',
              actionText: 'common.retry'.tr(context: context),
              onActionTap: () => cubit.loadPreview(bookingId),
            ),
            _ => const CancelBookingSkeletonWidget(),
          },
        );
      },
    );
  }
}

class _CancelReasonChip extends StatelessWidget {
  const _CancelReasonChip({
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: isSelected ? AppColors.brandNavy : AppColors.white,
    borderRadius: BorderRadius.circular(12.r),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        constraints: BoxConstraints(minHeight: 44.h),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isSelected ? AppColors.brandNavy : AppColors.border,
          ),
        ),
        child: Text(
          title,
          style: AppTextStyles.font14SemiBold.copyWith(
            color: isSelected ? AppColors.white : AppColors.brandNavy,
          ),
        ),
      ),
    ),
  );
}
