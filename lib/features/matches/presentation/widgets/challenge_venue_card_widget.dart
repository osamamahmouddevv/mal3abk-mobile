import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_card_widget.dart';
import '../../../../core/widgets/venue_thumbnail_widget.dart';
import '../../../explore/data/models/explore_venue_card_model.dart';

class ChallengeVenueCardWidget extends StatelessWidget {
  const ChallengeVenueCardWidget({
    required this.venue,
    required this.subtitle,
    required this.onSelect,
    super.key,
  });

  final ExploreVenueCardModel venue;
  final String subtitle;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) => CustomCardWidget(
    margin: EdgeInsets.only(bottom: 10.h),
    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
    borderRadius: 20,
    onTap: onSelect,
    child: Row(
      children: [
        VenueThumbnailWidget(
          imageUrl: venue.coverPhotoUrl,
          size: 64,
          borderRadius: 15,
        ),
        vSpace(12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                venue.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.font16Bold.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              hSpace(4),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.font12Regular.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        vSpace(10),
        CustomButton(
          text: 'matches.venue.pick'.tr(context: context),
          type: CustomButtonType.secondary,
          width: 72.w,
          height: 48.h,
          borderRadius: 13,
          onTap: onSelect,
        ),
      ],
    ),
  );
}
