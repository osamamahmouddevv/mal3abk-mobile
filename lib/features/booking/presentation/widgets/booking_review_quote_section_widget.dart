import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/animations/turf_shimmer_widget.dart';
import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_card_widget.dart';
import '../../data/models/booking_quote_response_model.dart';
import '../../../explore/data/models/venue_availability_model.dart';
import '../../../explore/presentation/cubit/pitch_booking_cubit.dart';
import 'booking_review_price_card_widget.dart';

class BookingReviewQuoteSectionWidget extends StatelessWidget {
  const BookingReviewQuoteSectionWidget({
    required this.quote,
    required this.quoteError,
    required this.isQuoting,
    required this.slot,
    super.key,
  });

  final BookingQuoteResponseModel? quote;
  final String? quoteError;
  final bool isQuoting;
  final SlotModel? slot;

  @override
  Widget build(BuildContext context) {
    if (quote == null && !isQuoting && quoteError != null) {
      return CustomCardWidget(
        padding: EdgeInsets.all(16.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(quoteError!.tr(context: context), textAlign: TextAlign.center),
            hSpace(12),
            CustomButton(
              text: 'common.retry'.tr(context: context),
              type: CustomButtonType.outline,
              height: 44.h,
              enabled: slot != null,
              onTap: () {
                if (slot != null) {
                  context.read<PitchBookingCubit>().fetchQuoteForSlot(slot!);
                }
              },
            ),
          ],
        ),
      );
    }

    if (quote == null) {
      return TurfShimmerWidget(
        child: Container(
          height: 180.h,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(color: AppColors.borderCard),
          ),
        ),
      );
    }

    return BookingReviewPriceCardWidget(quote: quote!);
  }
}
