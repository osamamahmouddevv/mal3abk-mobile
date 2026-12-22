import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/custom_card_widget.dart';
import '../../domain/challenge_venue_choice.dart';
import '../screens/pitch_picker_screen.dart';
import '../../../../core/styles/app_icons.dart';

/// The pitch a challenge proposes; tapping it opens [PitchPickerScreen].
/// [keepLabel] is shown when nothing is picked and the current pitch stays
/// (a counter-offer); otherwise "agree later".
class ChallengeVenueFieldWidget extends StatelessWidget {
  const ChallengeVenueFieldWidget({
    required this.choice,
    required this.onChanged,
    this.keepLabel,
    super.key,
  });

  final ChallengeVenueChoice? choice;
  final ValueChanged<ChallengeVenueChoice?> onChanged;
  final String? keepLabel;

  @override
  Widget build(BuildContext context) {
    String t(String key) => 'matches.venue.$key'.tr(context: context);
    final picked = choice;
    final (icon, color, title, subtitle) = switch (picked) {
      MalabakVenueChoice(:final name) => (
        AppIcons.stadiumRounded,
        AppColors.pitchGreen,
        name,
        t('on_mal3abk_short'),
      ),
      ExternalVenueChoice(:final venue) => (
        AppIcons.placeRounded,
        AppColors.brandRed,
        venue.name,
        t('outside_short'),
      ),
      _ => (
        AppIcons.addLocationAltOutlined,
        AppColors.textSecondary,
        keepLabel ?? t('tbd'),
        t('tap_to_pick'),
      ),
    };

    return CustomCardWidget(
      borderRadius: 14,
      onTap: () async {
        HapticFeedback.selectionClick();
        final result = await PitchPickerScreen.open(context);
        if (result != null) onChanged(result);
      },
      child: Row(
        children: [
          Icon(icon, color: color, size: 24.r),
          vSpace(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.font14SemiBold),
                hSpace(2),
                Text(subtitle, style: AppTextStyles.font12Regular),
              ],
            ),
          ),
          if (picked != null && picked is! VenueToBeAgreed)
            IconButton(
              tooltip: t('clear'),
              icon: const Icon(AppIcons.closeRounded),
              onPressed: () => onChanged(null),
            )
          else
            Text(
              t('pick'),
              style: AppTextStyles.font13SemiBold.copyWith(
                color: AppColors.brandRed,
              ),
            ),
        ],
      ),
    );
  }
}
