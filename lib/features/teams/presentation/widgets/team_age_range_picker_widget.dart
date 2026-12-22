import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/widgets/picker_field_widget.dart';
import '../../../../core/styles/app_icons.dart';

class TeamAgeRangePickerWidget extends StatelessWidget {
  const TeamAgeRangePickerWidget({
    required this.minAge,
    required this.maxAge,
    super.key,
  });

  final ValueNotifier<int?> minAge;
  final ValueNotifier<int?> maxAge;

  static const ranges = <(int, int)>[
    (15, 20),
    (20, 25),
    (25, 30),
    (30, 40),
    (40, 60),
  ];

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int?>(
      valueListenable: minAge,
      builder: (context, min, _) => ValueListenableBuilder<int?>(
        valueListenable: maxAge,
        builder: (context, max, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'teams.create.age_range'.tr(context: context),
              style: Theme.of(context).textTheme.titleSmall,
            ),
            hSpace(8),
            PickerFieldWidget(
              hint: 'teams.create.age_range_hint'.tr(context: context),
              icon: AppIcons.groups2Outlined,
              value: min == null || max == null ? null : '$min - $max',
              onTap: () async {
                final selected = await showModalBottomSheet<int>(
                  context: context,
                  showDragHandle: true,
                  builder: (context) => SafeArea(
                    child: ListView.separated(
                      shrinkWrap: true,
                      padding: EdgeInsets.all(16.r),
                      itemCount: ranges.length,
                      separatorBuilder: (_, _) => hSpace(8),
                      itemBuilder: (context, index) => ListTile(
                        title: Text(
                          '${ranges[index].$1} - ${ranges[index].$2}',
                        ),
                        trailing: const Icon(AppIcons.chevronLeftRounded),
                        onTap: () => Navigator.pop(context, index),
                      ),
                    ),
                  ),
                );
                if (selected == null) return;
                minAge.value = ranges[selected].$1;
                maxAge.value = ranges[selected].$2;
              },
            ),
          ],
        ),
      ),
    );
  }
}
