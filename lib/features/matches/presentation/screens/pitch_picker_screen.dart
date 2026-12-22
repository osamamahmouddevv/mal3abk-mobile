import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/extensions/app_display_extensions.dart';
import '../../../../core/location/location_service.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/bottom_action_bar_widget.dart';
import '../../../../core/widgets/custom_app_bar_widget.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_card_widget.dart';
import '../../../../core/widgets/custom_text_form_field.dart';
import '../../../explore/data/models/explore_venue_card_model.dart';
import '../../../explore/domain/use_cases/explore_venues_use_case.dart';
import '../../data/models/external_venue_suggestion_model.dart';
import '../../domain/challenge_venue_choice.dart';
import '../../domain/repos/matches_repo.dart';
import '../widgets/challenge_venue_card_widget.dart';
import '../widgets/pitch_picker_skeleton_widget.dart';
import 'external_venue_form_screen.dart';
import '../../../../core/styles/app_icons.dart';

/// Picks where a challenge is played: a pitch on Mal3abk near the player, one
/// outside the app that other teams already played at, or a new one.
class PitchPickerScreen extends HookWidget {
  const PitchPickerScreen({super.key});

  static Future<ChallengeVenueChoice?> open(BuildContext context) =>
      Navigator.of(context).push<ChallengeVenueChoice>(
        MaterialPageRoute(builder: (_) => const PitchPickerScreen()),
      );

  @override
  Widget build(BuildContext context) {
    String t(String key) => 'matches.venue.$key'.tr(context: context);
    final lang = context.locale.languageCode;
    final query = useTextEditingController();
    final alive = useRef(true);
    final near = useRef<GeoPoint?>(null);
    final venues = useState<List<ExploreVenueCardModel>?>(null);
    final suggestions = useState<List<ExternalVenueSuggestionModel>?>(null);
    useListenable(query);

    Future<void> loadSuggestions(String text) async {
      final result = await sl<MatchesRepo>().suggestExternalVenues(
        query: text,
        near: near.value,
      );
      if (!alive.value) return;
      suggestions.value = result.maybeWhen(
        success: (items) => items,
        orElse: () => const [],
      );
    }

    useEffect(() {
      () async {
        near.value = await sl<LocationService>().lastKnown();
        final result = await sl<ExploreVenuesUseCase>()(
          near: near.value,
          pageSize: 30,
        );
        if (!alive.value) return;
        venues.value = result.maybeWhen(
          success: (page) => page.items,
          orElse: () => const [],
        );
        await loadSuggestions('');
      }();
      return () => alive.value = false;
    }, const []);

    final debounce = useRef<Timer?>(null);
    useEffect(
      () =>
          () => debounce.value?.cancel(),
      const [],
    );

    final text = query.text.trim().toLowerCase();
    final shownVenues = (venues.value ?? const <ExploreVenueCardModel>[])
        .where(
          (v) =>
              text.isEmpty ||
              v.name.toLowerCase().contains(text) ||
              v.area.toLowerCase().contains(text),
        )
        .toList();
    final loading = venues.value == null || suggestions.value == null;

    String distance(double? km) {
      if (km == null) return '';
      final digits = km
          .toStringAsFixed(1)
          .split('')
          .map((c) => int.tryParse(c)?.toLocalizedDigits(lang) ?? c)
          .join();
      return ' · ${'matches.venue.km'.tr(context: context, args: [digits])}';
    }

    Future<void> addNew() async {
      final venue = await ExternalVenueFormScreen.open(
        context,
        initialName: query.text,
      );
      if (venue != null && context.mounted) {
        Navigator.of(context).pop(ExternalVenueChoice(venue));
      }
    }

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: CustomAppBarWidget(title: t('pick_title')),
      bottomNavigationBar: BottomActionBarWidget(
        child: CustomButton(
          text: t('add_other'),
          type: CustomButtonType.outline,
          height: 74.h,
          borderRadius: 20,
          dashedBorder: true,
          borderColor: AppColors.borderInput,
          icon: Icon(AppIcons.addRounded, size: 24.r),
          onTap: addNew,
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          children: [
            CustomTextFormField(
              controller: query,
              hintText: t('search_hint'),
              prefixIcon: const Icon(AppIcons.searchRounded),
              onChanged: (value) {
                debounce.value?.cancel();
                debounce.value = Timer(
                  const Duration(milliseconds: 350),
                  () => loadSuggestions(value),
                );
              },
            ),
            hSpace(16),
            if (loading)
              const PitchPickerSkeletonWidget()
            else ...[
              Text(t('on_mal3abk'), style: AppTextStyles.font15Bold),
              hSpace(8),
              if (shownVenues.isEmpty)
                Padding(
                  padding: EdgeInsets.only(bottom: 8.h),
                  child: Text(
                    t('none_on_mal3abk'),
                    style: AppTextStyles.font12Regular,
                  ),
                ),
              for (final v in shownVenues)
                ChallengeVenueCardWidget(
                  venue: v,
                  subtitle: '${v.area}${distance(v.distanceKm)}',
                  onSelect: () {
                    HapticFeedback.selectionClick();
                    Navigator.of(
                      context,
                    ).pop(MalabakVenueChoice(id: v.venueId, name: v.name));
                  },
                ),
              hSpace(16),
              Text(t('outside_title'), style: AppTextStyles.font15Bold),
              hSpace(2),
              Text(t('outside_note'), style: AppTextStyles.font12Regular),
              hSpace(8),
              if (suggestions.value!.isEmpty)
                Text(t('none_outside'), style: AppTextStyles.font12Regular),
              for (final s in suggestions.value!)
                CustomCardWidget(
                  margin: EdgeInsets.only(bottom: 8.h),
                  borderRadius: 14,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    Navigator.of(context).pop(ExternalVenueChoice(s.venue));
                  },
                  child: Row(
                    children: [
                      Icon(
                        AppIcons.placeRounded,
                        color: AppColors.brandRed,
                        size: 22.r,
                      ),
                      vSpace(12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.name, style: AppTextStyles.font14SemiBold),
                            hSpace(2),
                            Text(
                              '${'matches.venue.times_played'.tr(context: context, args: [s.timesPlayed.toLocalizedDigits(lang)])}${distance(s.distanceKm)}',
                              style: AppTextStyles.font12Regular,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
