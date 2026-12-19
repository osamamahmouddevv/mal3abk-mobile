import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/extensions/app_display_extensions.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/utils/cairo_time.dart';
import '../../data/models/cancel_preview_model.dart';
import '../../data/models/player_booking_detail_model.dart';

class CancelRefundBoxWidget extends StatefulWidget {
  const CancelRefundBoxWidget({
    required this.preview,
    required this.booking,
    super.key,
  });

  final CancelPreviewModel preview;
  final PlayerBookingDetailModel? booking;

  @override
  State<CancelRefundBoxWidget> createState() => _CancelRefundBoxWidgetState();
}

class _CancelRefundBoxWidgetState extends State<CancelRefundBoxWidget> {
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
    final deadline = widget.preview.cancellationDeadlineUtc?.toUtc();
    final remaining = deadline?.difference(_now);
    final expired = remaining == null || remaining <= Duration.zero;
    final hasRefund = !expired && widget.preview.estimatedRefundAmount > 0;
    final (background, foreground) = hasRefund
        ? (AppColors.successLight, AppColors.successText)
        : (AppColors.redLight, AppColors.redDark);
    String t(String key, [List<String>? args]) =>
        'booking.cancel.$key'.tr(context: context, args: args);
    String amount(double value) =>
        '${value.round().toLocalizedDigits(lang)} ج.م';

    final deadlineLabel = deadline == null
        ? ''
        : CairoTime.dayAndTime(deadline, lang);
    final durationLabel = remaining == null || expired
        ? ''
        : t('remaining_time', [
            remaining.inHours.toLocalizedDigits(lang),
            remaining.inMinutes.remainder(60).toLocalizedDigits(lang),
          ]);

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            hasRefund
                ? t('free_remaining', [durationLabel])
                : t('expired_header', [deadlineLabel]),
            style: AppTextStyles.font15Bold.copyWith(color: foreground),
          ),
          if (widget.booking case final booking?) ...[
            hSpace(12),
            _AmountRow(
              title: t('paid_deposit_amount'),
              amount: amount(booking.depositAmount),
              color: foreground,
            ),
            hSpace(8),
            _AmountRow(
              title: t('refund_amount_short'),
              amount: amount(
                hasRefund ? widget.preview.estimatedRefundAmount : 0,
              ),
              color: foreground,
              emphasized: true,
            ),
          ] else ...[
            hSpace(8),
            Text(
              hasRefund
                  ? t('refund_amount', [
                      widget.preview.estimatedRefundAmount
                          .round()
                          .toLocalizedDigits(lang),
                      widget.preview.refundPercentage.round().toLocalizedDigits(
                        lang,
                      ),
                    ])
                  : t('no_refund'),
              style: AppTextStyles.font14SemiBold.copyWith(color: foreground),
            ),
          ],
          if (widget.preview.policySummary case final policy?
              when policy.isNotEmpty) ...[
            hSpace(10),
            Text(
              policy,
              style: AppTextStyles.font12Regular.copyWith(color: foreground),
            ),
          ] else if (hasRefund) ...[
            hSpace(10),
            Text(
              t('free_note'),
              style: AppTextStyles.font12Regular.copyWith(color: foreground),
            ),
          ] else ...[
            hSpace(10),
            Text(
              t('late_note'),
              style: AppTextStyles.font12Regular.copyWith(color: foreground),
            ),
          ],
        ],
      ),
    );
  }
}

class _AmountRow extends StatelessWidget {
  const _AmountRow({
    required this.title,
    required this.amount,
    required this.color,
    this.emphasized = false,
  });

  final String title;
  final String amount;
  final Color color;
  final bool emphasized;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        title,
        style:
            (emphasized
                    ? AppTextStyles.font15Bold
                    : AppTextStyles.font14Regular)
                .copyWith(color: color),
      ),
      Text(
        amount,
        style:
            (emphasized
                    ? AppTextStyles.font20Bold
                    : AppTextStyles.font14SemiBold)
                .copyWith(color: color),
      ),
    ],
  );
}
