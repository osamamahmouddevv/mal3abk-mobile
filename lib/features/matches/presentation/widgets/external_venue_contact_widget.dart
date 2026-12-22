import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/widgets/app_top_snack_bar.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../data/models/external_venue_model.dart';
import '../../../../core/styles/app_icons.dart';

/// Call the pitch outside Mal3abk to book it, or open it in Google Maps.
class ExternalVenueContactWidget extends StatelessWidget {
  const ExternalVenueContactWidget({required this.venue, super.key});

  final ExternalVenueModel venue;

  @override
  Widget build(BuildContext context) {
    String t(String key) => 'matches.venue.$key'.tr(context: context);

    Future<void> open(Uri uri) async {
      HapticFeedback.selectionClick();
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened && context.mounted) {
        AppTopSnackBar.showError(context, t('open_failed'));
      }
    }

    return Row(
      children: [
        Expanded(
          child: CustomButton(
            text: t('call'),
            type: CustomButtonType.outline,
            height: 42.h,
            borderRadius: 12,
            icon: Icon(AppIcons.callRounded, size: 18.r),
            onTap: () => open(venue.callUri),
          ),
        ),
        vSpace(10),
        Expanded(
          child: CustomButton(
            text: t('directions'),
            type: CustomButtonType.outline,
            height: 42.h,
            borderRadius: 12,
            icon: Icon(AppIcons.mapRounded, size: 18.r),
            onTap: () => open(venue.mapUri),
          ),
        ),
      ],
    );
  }
}
