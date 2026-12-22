import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/utils/cairo_time.dart';
import '../../../../core/widgets/app_top_snack_bar.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/mal3abak_loading_widget.dart';
import '../../../explore/data/models/venue_availability_model.dart';
import '../../../explore/domain/use_cases/get_venue_availability_use_case.dart';
import '../../data/models/match_details_model.dart';
import '../../domain/repos/matches_repo.dart';
import '../../../../core/styles/app_icons.dart';

/// The match's hour was booked by someone else at the venue. Captains pick
/// another free hour there, which goes to the other team as a new challenge;
/// everyone else waits for them.
class MatchHourTakenCardWidget extends StatelessWidget {
  const MatchHourTakenCardWidget({
    required this.details,
    required this.onMoved,
    super.key,
  });

  final MatchDetailsModel details;
  final VoidCallback onMoved;

  @override
  Widget build(BuildContext context) {
    String t(String key, [List<String> args = const []]) =>
        'matches.deadline.$key'.tr(context: context, args: args);
    final match = details.match;

    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColors.redLight,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColors.redBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                AppIcons.eventBusyRounded,
                color: AppColors.redText,
                size: 22.r,
              ),
              vSpace(8),
              Expanded(
                child: Text(
                  t('hour_taken_title'),
                  style: AppTextStyles.font15Bold,
                ),
              ),
            ],
          ),
          hSpace(6),
          Text(
            t('hour_taken_body', [match.venueName ?? '']),
            style: AppTextStyles.font13Regular,
          ),
          if (details.canLead) ...[
            hSpace(12),
            CustomButton(
              text: t('pick_another_hour'),
              height: 46.h,
              borderRadius: 12,
              icon: Icon(AppIcons.scheduleRounded, size: 18.r),
              textStyle: AppTextStyles.font15Bold.copyWith(
                color: AppColors.white,
              ),
              onTap: () async {
                final moved = await showModalBottomSheet<bool>(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (_) => _FreeHoursSheet(details: details),
                );
                if (moved == true) onMoved();
              },
            ),
          ] else ...[
            hSpace(6),
            Text(t('waiting_captain'), style: AppTextStyles.font12SemiBold),
          ],
        ],
      ),
    );
  }
}

class _FreeHoursSheet extends HookWidget {
  const _FreeHoursSheet({required this.details});

  final MatchDetailsModel details;

  @override
  Widget build(BuildContext context) {
    String t(String key) => 'matches.deadline.$key'.tr(context: context);
    final lang = context.locale.languageCode;
    final match = details.match;
    final start = CairoTime.fromUtc(match.scheduledStartUtc);
    final day = useState(DateTime(start.year, start.month, start.day));
    final slots = useState<List<(SlotModel, String)>?>(null);
    final sending = useState(false);

    useEffect(() {
      var alive = true;
      slots.value = null;
      () async {
        final result = await sl<GetVenueAvailabilityUseCase>()(
          match.venueId!,
          DateFormat('yyyy-MM-dd').format(day.value),
        );
        if (!alive) return;
        final earliest = DateTime.now().toUtc().add(const Duration(hours: 2));
        slots.value = result.maybeWhen(
          success: (availability) => [
            for (final pitch in availability.pitches)
              if (match.pitchId == null || pitch.pitchId == match.pitchId)
                for (final slot in pitch.slots)
                  if (slot.isAvailable &&
                      DateTime.parse(slot.startUtc).isAfter(earliest))
                    (slot, pitch.pitchId),
          ]..sort((a, b) => a.$1.startUtc.compareTo(b.$1.startUtc)),
          orElse: () => const [],
        );
      }();
      return () => alive = false;
    }, [day.value]);

    Future<void> pick(SlotModel slot, String pitchId) async {
      sending.value = true;
      final result = await sl<MatchesRepo>().proposeNewTime(
        match.id,
        teamId: details.myTeam!.id,
        newStartUtc: DateTime.parse(slot.startUtc),
        durationMinutes: match.durationMinutes,
        pitchId: pitchId,
      );
      sending.value = false;
      if (!context.mounted) return;
      result.when(
        success: (_) {
          HapticFeedback.mediumImpact();
          AppTopSnackBar.showSuccess(context, t('moved_done'));
          Navigator.of(context).pop(true);
        },
        failure: (failure) {
          HapticFeedback.heavyImpact();
          AppTopSnackBar.showError(
            context,
            failure.message.tr(context: context),
          );
        },
      );
    }

    final hours = slots.value;
    final seen = <String>{};
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.75,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 18.h, 16.w, 12.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(t('pick_another_hour'), style: AppTextStyles.font18Bold),
              hSpace(4),
              Text(t('pick_note'), style: AppTextStyles.font12Regular),
              hSpace(12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (var i = 0; i < 7; i++)
                      Padding(
                        padding: EdgeInsetsDirectional.only(end: 8.w),
                        child: ChoiceChip(
                          label: Text(
                            CairoTime.dayLabel(
                              CairoTime.today().add(Duration(days: i)),
                              lang,
                              today: 'home.today'.tr(context: context),
                              tomorrow: 'home.tomorrow'.tr(context: context),
                            ),
                          ),
                          selected:
                              day.value ==
                              CairoTime.today().add(Duration(days: i)),
                          onSelected: (_) => day.value = CairoTime.today().add(
                            Duration(days: i),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              hSpace(12),
              if (hours == null || sending.value)
                const Center(child: Mal3abakLoadingWidget())
              else if (hours.isEmpty)
                Text(t('no_free_hours'), style: AppTextStyles.font13Regular)
              else
                Flexible(
                  child: SingleChildScrollView(
                    child: Wrap(
                      spacing: 8.w,
                      runSpacing: 8.h,
                      children: [
                        for (final (slot, pitchId) in hours)
                          if (seen.add(slot.startUtc))
                            ActionChip(
                              label: Text(
                                CairoTime.time(
                                  DateTime.parse(slot.startUtc),
                                  lang,
                                ),
                              ),
                              onPressed: () => pick(slot, pitchId),
                            ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
