import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/styles/app_colors.dart';
import '../../../../core/widgets/custom_app_bar_widget.dart';
import 'booking_review_skeleton_widget.dart';

class BookingReviewLoadingWidget extends StatelessWidget {
  const BookingReviewLoadingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: CustomAppBarWidget(
        title: 'booking.review_title'.tr(context: context),
      ),
      body: const BookingReviewSkeletonWidget(),
    );
  }
}
