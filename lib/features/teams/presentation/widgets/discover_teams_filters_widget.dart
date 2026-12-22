import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/picker_field_widget.dart';
import '../../../reference/data/models/governorate_model.dart';
import '../../../reference/presentation/cubit/governorates_cubit.dart';
import '../../../reference/presentation/widgets/governorate_area_picker_bloc_builder.dart';
import '../../data/models/team_discovery_filters.dart';
import '../../../../core/styles/app_icons.dart';

class DiscoverTeamsFiltersWidget extends StatelessWidget {
  const DiscoverTeamsFiltersWidget({
    required this.filters,
    required this.onApply,
    super.key,
  });

  final TeamDiscoveryFilters filters;
  final ValueChanged<TeamDiscoveryFilters> onApply;

  @override
  Widget build(BuildContext context) {
    final tooltip = 'teams.list.filters'.tr(context: context);
    return IconButton(
      tooltip: tooltip,
      icon: const Icon(AppIcons.tuneRounded),
      style: IconButton.styleFrom(
        minimumSize: Size(48.w, 44.h),
        padding: EdgeInsets.zero,
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.brandNavy,
        side: const BorderSide(color: AppColors.borderInput),
        shape: const StadiumBorder(),
      ),
      onPressed: () async {
        final result = await showModalBottomSheet<TeamDiscoveryFilters>(
          context: context,
          useRootNavigator: true,
          isScrollControlled: true,
          showDragHandle: false,
          backgroundColor: AppColors.transparent,
          barrierColor: AppColors.brandNavy.withValues(alpha: 0.48),
          builder: (_) => BlocProvider.value(
            value: context.read<GovernoratesCubit>(),
            child: DiscoverTeamsFilterSheet(initialFilters: filters),
          ),
        );
        if (result != null) onApply(result);
      },
    );
  }
}

class DiscoverTeamsFilterSheet extends StatefulWidget {
  const DiscoverTeamsFilterSheet({required this.initialFilters, super.key});

  final TeamDiscoveryFilters initialFilters;

  @override
  DiscoverTeamsFilterSheetState createState() =>
      DiscoverTeamsFilterSheetState();
}

class DiscoverTeamsFilterSheetState extends State<DiscoverTeamsFilterSheet> {
  late final ValueNotifier<GovernorateModel?> governorate;
  late final ValueNotifier<String?> area;
  late int? minAge = widget.initialFilters.minAge;
  late int? maxAge = widget.initialFilters.maxAge;
  late double? minRating = widget.initialFilters.minRating;
  late String? sortBy = widget.initialFilters.sortBy;

  @override
  void initState() {
    super.initState();
    governorate = ValueNotifier<GovernorateModel?>(null);
    area = ValueNotifier<String?>(widget.initialFilters.district);
  }

  @override
  void dispose() {
    governorate.dispose();
    area.dispose();
    super.dispose();
  }

  Future<void> pickAge() async {
    final ranges = <(int, int)>[
      (15, 20),
      (20, 25),
      (25, 30),
      (30, 40),
      (40, 60),
    ];
    final selected = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (context) => ListView.separated(
        shrinkWrap: true,
        padding: EdgeInsets.all(16.r),
        itemCount: ranges.length,
        separatorBuilder: (_, _) => hSpace(8),
        itemBuilder: (context, index) => ListTile(
          title: Text('${ranges[index].$1} - ${ranges[index].$2}'),
          onTap: () => Navigator.pop(context, index),
        ),
      ),
    );
    if (selected == null) return;
    setState(() {
      minAge = ranges[selected].$1;
      maxAge = ranges[selected].$2;
    });
  }

  Future<void> pickRating() async {
    final values = <double?>[null, 1200, 1400, 1600, 1800];
    final selected = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (context) => ListView.separated(
        shrinkWrap: true,
        padding: EdgeInsets.all(16.r),
        itemCount: values.length,
        separatorBuilder: (_, _) => hSpace(8),
        itemBuilder: (context, index) => ListTile(
          title: Text(
            values[index] == null
                ? 'teams.list.any_rating'.tr(context: context)
                : values[index]!.round().toString(),
          ),
          onTap: () => Navigator.pop(context, index),
        ),
      ),
    );
    if (selected != null) setState(() => minRating = values[selected]);
  }

  @override
  Widget build(BuildContext context) {
    final city = governorate.value?.nameAr ?? widget.initialFilters.city;
    return Material(
      color: AppColors.white,
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.78,
          ),
          child: ListView(
            padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 16.h),
            shrinkWrap: true,
            children: [
              Center(
                child: Container(
                  width: 38.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: AppColors.lightSurfaceDeep,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
              ),
              hSpace(16),
              Text(
                'teams.list.filters_title'.tr(context: context),
                style: AppTextStyles.font18Bold,
              ),
              hSpace(14),
              GovernorateAreaPickerBlocBuilder(
                label: 'teams.list.location'.tr(context: context),
                governorate: governorate,
                area: area,
                isRequired: false,
                initialCity: widget.initialFilters.governorate,
                initialArea: widget.initialFilters.district,
              ),
              hSpace(12),
              PickerFieldWidget(
                hint: 'teams.list.age_filter'.tr(context: context),
                icon: AppIcons.groups2Outlined,
                value: minAge == null || maxAge == null
                    ? null
                    : '$minAge - $maxAge',
                onTap: pickAge,
              ),
              hSpace(10),
              PickerFieldWidget(
                hint: 'teams.list.rating_filter'.tr(context: context),
                icon: AppIcons.starBorderRounded,
                value: minRating?.round().toString(),
                onTap: pickRating,
              ),
              hSpace(10),
              SwitchListTile.adaptive(
                shape: RoundedRectangleBorder(
                  side: const BorderSide(color: AppColors.lightSurfaceDeep),
                  borderRadius: BorderRadius.circular(14.r),
                ),
                activeTrackColor: AppColors.brandNavy,
                contentPadding: EdgeInsets.symmetric(horizontal: 12.w),
                title: Text('teams.list.nearest'.tr(context: context)),
                value: sortBy == 'nearest',
                onChanged: (value) =>
                    setState(() => sortBy = value ? 'nearest' : null),
              ),
              hSpace(12),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: CustomButton(
                      text: 'teams.list.apply_filters'.tr(context: context),
                      type: CustomButtonType.secondary,
                      borderRadius: 14,
                      height: 48.h,
                      onTap: () => Navigator.pop(
                        context,
                        TeamDiscoveryFilters(
                          city: city,
                          governorate:
                              governorate.value?.nameAr ??
                              widget.initialFilters.governorate,
                          district: area.value,
                          minRating: minRating,
                          minAge: minAge,
                          maxAge: maxAge,
                          sortBy: sortBy,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    flex: 2,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: Size(0, 48.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                        side: const BorderSide(
                          color: AppColors.lightSurfaceDeep,
                        ),
                      ),
                      onPressed: () =>
                          Navigator.pop(context, const TeamDiscoveryFilters()),
                      child: Text(
                        'teams.list.clear_filters'.tr(context: context),
                        style: AppTextStyles.font14SemiBold.copyWith(
                          color: AppColors.brandNavy,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
