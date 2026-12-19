import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/custom_card_widget.dart';

class BookingPolicyCardWidget extends StatelessWidget {
  const BookingPolicyCardWidget({required this.policy, super.key});

  final String? policy;

  @override
  Widget build(BuildContext context) {
    final value = policy?.trim();
    return CustomCardWidget(
      borderRadius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'booking.details.policy_title'.tr(context: context),
            style: AppTextStyles.font15Bold,
          ),
          hSpace(10),
          Text(
            value == null || value.isEmpty
                ? 'booking.details.policy_unavailable'.tr(context: context)
                : value,
            style: AppTextStyles.font13Regular.copyWith(
              color: value == null || value.isEmpty
                  ? AppColors.textSecondary
                  : AppColors.textPrimary,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }
}
