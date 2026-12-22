import 'dart:async';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/extensions/app_display_extensions.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_shadows.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/utils/cairo_time.dart';
import '../../../../core/widgets/custom_card_widget.dart';
import '../../data/models/booking_status.dart';
import '../../data/models/player_booking_detail_model.dart';
import '../../../../core/styles/app_icons.dart';

class BookingRejectedBannerWidget extends StatefulWidget {
  const BookingRejectedBannerWidget({required this.booking, super.key});

  final PlayerBookingDetailModel booking;

  @override
  State<BookingRejectedBannerWidget> createState() =>
      _BookingRejectedBannerWidgetState();
}

class _BookingRejectedBannerWidgetState
    extends State<BookingRejectedBannerWidget> {
  Timer? _timer;
  DateTime _now = DateTime.now().toUtc();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() => _now = DateTime.now().toUtc());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.locale.languageCode;
    final latestProof = widget.booking.proofs.firstOrNull;
    final latestRejection = widget.booking.statusHistory
        .where((entry) => entry.status == BookingStatus.rejected)
        .lastOrNull;
    final rejectedAt = latestRejection?.changedAtUtc;
    final rejectionTime = rejectedAt ?? latestProof?.uploadedAtUtc;
    final holdDeadline = switch (widget.booking.holdExpiresAtUtc) {
      final String value => CairoTime.parseUtc(value),
      _ => null,
    };
    final remainingMinutes = holdDeadline?.difference(_now).inMinutes;
    final reason = (latestProof?.rejectionReason ?? latestRejection?.reason)
        ?.trim();

    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColors.redLight,
        border: Border.all(color: AppColors.redBorder),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                AppIcons.cancelRounded,
                color: AppColors.redDark,
                size: 22.r,
              ),
              vSpace(8),
              Expanded(
                child: Text(
                  'booking.details.rejected_title'.tr(context: context),
                  style: AppTextStyles.font16Bold.copyWith(
                    color: AppColors.redDark,
                  ),
                ),
              ),
            ],
          ),
          hSpace(10),
          Container(
            padding: EdgeInsets.all(12.r),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (rejectionTime != null)
                  Text(
                    'booking.details.rejection_meta'.tr(
                      context: context,
                      args: [
                        CairoTime.time(CairoTime.parseUtc(rejectionTime), lang),
                      ],
                    ),
                    style: AppTextStyles.font12Regular.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                hSpace(6),
                Text(
                  reason == null || reason.isEmpty
                      ? 'booking.details.rejected_fallback'.tr(context: context)
                      : reason,
                  style: AppTextStyles.font14Bold.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          hSpace(10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                AppIcons.scheduleRounded,
                color: AppColors.redDark,
                size: 18.r,
              ),
              vSpace(7),
              Expanded(
                child: Text(
                  remainingMinutes == null
                      ? 'booking.details.reupload_prompt'.tr(context: context)
                      : remainingMinutes > 0
                      ? 'booking.details.hold_remaining'.tr(
                          context: context,
                          args: [remainingMinutes.toLocalizedDigits(lang)],
                        )
                      : 'booking.details.hold_expired'.tr(context: context),
                  style: AppTextStyles.font12Regular.copyWith(
                    color: AppColors.redDark,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class BookingRejectedReceiptCardWidget extends StatelessWidget {
  const BookingRejectedReceiptCardWidget({
    required this.booking,
    required this.onTap,
    super.key,
  });

  final PlayerBookingDetailModel booking;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final proof = booking.proofs.firstOrNull;
    if (proof == null) return const SizedBox.shrink();
    final lang = context.locale.languageCode;

    return CustomCardWidget(
      borderRadius: 18,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'booking.details.receipt_title'.tr(context: context),
            style: AppTextStyles.font16Bold,
          ),
          hSpace(12),
          Row(
            children: [
              _ReceiptThumbnail(contentType: proof.contentType),
              vSpace(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      proof.originalFileName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textDirection: TextDirection.ltr,
                      style: AppTextStyles.font14Bold,
                    ),
                    hSpace(5),
                    Text(
                      'booking.details.receipt_uploaded'.tr(
                        context: context,
                        args: [
                          CairoTime.dayAndTime(
                            CairoTime.parseUtc(proof.uploadedAtUtc),
                            lang,
                          ),
                        ],
                      ),
                      style: AppTextStyles.font12Regular.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    hSpace(6),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.redLight,
                        borderRadius: BorderRadius.circular(99.r),
                      ),
                      child: Text(
                        'booking.details.receipt_rejected'.tr(context: context),
                        style: AppTextStyles.font11Bold.copyWith(
                          color: AppColors.redDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(AppIcons.openInNewRounded, size: 18.r),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReceiptThumbnail extends StatelessWidget {
  const _ReceiptThumbnail({required this.contentType});

  final String contentType;

  @override
  Widget build(BuildContext context) {
    final image = contentType.startsWith('image/');
    return Container(
      width: 64.r,
      height: 76.r,
      decoration: BoxDecoration(
        color: AppColors.lightSurface,
        borderRadius: BorderRadius.circular(10.r),
        boxShadow: AppShadows.card,
      ),
      child: Icon(
        image ? AppIcons.imageOutlined : AppIcons.pictureAsPdfOutlined,
        color: AppColors.textSecondary,
        size: 25.r,
      ),
    );
  }
}
