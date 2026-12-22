import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/notifications/presentation/cubit/unread_notifications_cubit.dart';
import '../../features/home/presentation/widgets/home_booking_bottom_sheet_widget.dart';
import '../routes/routes.dart';
import '../styles/app_icons.dart';
import 'custom_bottom_nav_bar_widget.dart';

/// App-wide 5-tab navigation bar rendered once by the main shell.
class MainNavBarWidget extends StatelessWidget {
  const MainNavBarWidget({
    required this.currentIndex,
    required this.onTap,
    super.key,
  });

  static const List<String> tabRoutes = [
    AppRoutes.home,
    AppRoutes.exploreList,
    AppRoutes.myBookings,
    AppRoutes.myTeams,
    AppRoutes.myProfile,
  ];

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UnreadNotificationsCubit, int>(
      builder: (context, unreadCount) => CustomBottomNavBarWidget(
        currentIndex: currentIndex,
        onTap: onTap,
        items: [
          CustomBottomNavBarItem(
            title: 'home.nav_home'.tr(context: context),
            icon: AppIcons.home,
            selectedIcon: AppIcons.homeActive,
          ),
          CustomBottomNavBarItem(
            title: 'home.nav_explore'.tr(context: context),
            icon: AppIcons.explore,
            selectedIcon: AppIcons.exploreActive,
          ),
          CustomBottomNavBarItem(
            title: 'home.quick_booking.nav_action'.tr(context: context),
            icon: AppIcons.bookings,
            selectedIcon: AppIcons.bookingsActive,
            isAction: true,
            action: () => HomeBookingBottomSheetWidget.show(context),
          ),
          CustomBottomNavBarItem(
            title: 'home.nav_teams'.tr(context: context),
            icon: AppIcons.teams,
            selectedIcon: AppIcons.teamsActive,
            badgeCount: unreadCount,
            attention: unreadCount > 0,
          ),
          CustomBottomNavBarItem(
            title: 'home.nav_profile'.tr(context: context),
            icon: AppIcons.profile,
            selectedIcon: AppIcons.profileActive,
          ),
        ],
      ),
    );
  }
}
