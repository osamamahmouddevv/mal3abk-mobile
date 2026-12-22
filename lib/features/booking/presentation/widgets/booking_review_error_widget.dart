import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/custom_app_bar_widget.dart';
import '../../../../core/widgets/custom_card_widget.dart';
import '../../../../core/styles/app_icons.dart';

class BookingReviewErrorWidget extends StatelessWidget {
  const BookingReviewErrorWidget({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: CustomAppBarWidget(
        title: 'booking.review_title'.tr(context: context),
      ),
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(16.r),
          child: CustomCardWidget(
            padding: EdgeInsets.all(20.r),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  AppIcons.errorOutlineRounded,
                  color: AppColors.redText,
                  size: 42.r,
                ),
                hSpace(12),
                Text(
                  message.tr(context: context),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.font14Medium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
