import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_icons.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/app_top_snack_bar.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_card_widget.dart';

class DepositWalletCardWidget extends StatelessWidget {
  const DepositWalletCardWidget({
    required this.accountNumber,
    required this.recipientName,
    required this.bookingNo,
    required this.label,
    this.instructions,
    super.key,
  });

  final String accountNumber;
  final String recipientName;
  final String bookingNo;
  final String? instructions;
  final String label;

  @override
  Widget build(BuildContext context) {
    final wallet = accountNumber;
    final bookingReference = bookingNo;
    final recipient = recipientName;
    final displayLabel = label;

    return CustomCardWidget(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(displayLabel, style: AppTextStyles.font12Regular),
          hSpace(10),
          Row(
            children: [
              // The digits read left to right, but the number sits at the
              // start of the row under its label in both languages.
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    wallet,
                    textDirection: TextDirection.ltr,
                    style: AppTextStyles.font18Bold.copyWith(
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
              CustomButton(
                text: 'booking.deposit.copy'.tr(context: context),
                type: CustomButtonType.outline,
                height: 40.h,
                borderRadius: 10,
                backgroundColor: AppColors.white,
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                icon: Icon(AppIcons.copyRounded, size: 16.r),
                textStyle: AppTextStyles.font13SemiBold.copyWith(
                  color: AppColors.brandNavy,
                ),
                onTap: () {
                  HapticFeedback.lightImpact();
                  Clipboard.setData(ClipboardData(text: wallet));
                  AppTopSnackBar.showSuccess(
                    context,
                    'booking.deposit.copied'.tr(context: context),
                  );
                },
              ),
            ],
          ),
          hSpace(10),
          Row(
            children: [
              Text(
                'booking.deposit.recipient'.tr(context: context),
                style: AppTextStyles.font14Regular,
              ),
              const Spacer(),
              Text(recipient, style: AppTextStyles.font14SemiBold),
            ],
          ),
          if (instructions != null && instructions!.isNotEmpty) ...[
            hSpace(10),
            Text(
              instructions!,
              style: AppTextStyles.font12Regular.copyWith(
                color: AppColors.brandNavy,
              ),
            ),
          ],
          hSpace(14),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 13.h),
            decoration: BoxDecoration(
              color: AppColors.lightGrayBackground,
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Text(
              'booking.deposit.tip'.tr(
                context: context,
                args: [bookingReference],
              ),
              style: AppTextStyles.font13Regular.copyWith(
                color: AppColors.textBody,
                height: 21 / 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
