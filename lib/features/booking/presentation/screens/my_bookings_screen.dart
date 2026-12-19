import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/animations/app_animations.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/widgets/custom_tab_bar_widget.dart';
import '../../../../core/widgets/page_title_header_widget.dart';
import '../cubit/my_bookings_cubit.dart';
import '../cubit/my_bookings_tab.dart';
import '../widgets/my_bookings_bloc_builder.dart';

class MyBookingsScreen extends HookWidget {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final selected = useState(MyBookingsTab.upcoming);
    final pageController = usePageController();

    void goToTab(MyBookingsTab tab) {
      selected.value = tab;
      pageController.animateToPage(
        tab.index,
        duration: AppAnimations.duration(context, AppAnimations.page),
        curve: AppAnimations.standard,
      );
    }

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      body: Container(
        margin: EdgeInsets.only(top: 8.r),
        decoration: BoxDecoration(
          color: AppColors.pageBackground,
          borderRadius: BorderRadius.vertical(top: Radius.circular(38.r)),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.vertical(top: Radius.circular(37.r)),
          child: Column(
            children: [
              PageTitleHeaderWidget(
                title: 'booking.my_bookings_title'.tr(context: context),
                bottom: CustomTabBarWidget(
                  tabs: [
                    'booking.upcoming_tab'.tr(context: context),
                    'booking.pending_tab'.tr(context: context),
                    'booking.past_tab'.tr(context: context),
                    'booking.cancelled_tab'.tr(context: context),
                  ],
                  selectedIndex: selected.value.index,
                  indicatorColor: AppColors.brandRed,
                  showTopBorder: false,
                  onTabSelected: (index) {
                    HapticFeedback.selectionClick();
                    goToTab(MyBookingsTab.values[index]);
                  },
                ),
              ),
              Expanded(
                child: PageView(
                  controller: pageController,
                  physics: const BouncingScrollPhysics(),
                  onPageChanged: (index) {
                    HapticFeedback.selectionClick();
                    final tab = MyBookingsTab.values[index];
                    selected.value = tab;
                    context.read<MyBookingsCubit>().load(tab);
                  },
                  children: [
                    for (final tab in MyBookingsTab.values)
                      MyBookingsBlocBuilder(key: ValueKey(tab)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
