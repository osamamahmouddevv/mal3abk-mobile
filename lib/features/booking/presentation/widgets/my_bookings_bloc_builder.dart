import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/animations/state_switcher_widget.dart';
import '../../../../core/app/app_spaces.dart';
import '../../../../core/extensions/app_display_extensions.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/utils/cairo_time.dart';
import '../../../../core/widgets/booking_card_widget.dart';
import '../../../../core/widgets/custom_state_widget.dart';
import '../../../../core/widgets/fade_slide_in_widget.dart';
import '../../../../core/widgets/shimmer_list_skeleton_widget.dart';
import '../../../main_shell/presentation/widgets/main_shell_scope_widget.dart';
import '../../data/models/booking_status.dart';
import '../../data/models/player_booking_summary_model.dart';
import '../cubit/my_bookings_cubit.dart';
import '../cubit/my_bookings_state.dart';
import '../cubit/my_bookings_tab.dart';
import 'booking_status_style.dart';
import '../../../../core/animations/ball_refresh_indicator.dart';
import '../../../../core/styles/app_icons.dart';

class MyBookingsBlocBuilder extends StatelessWidget {
  const MyBookingsBlocBuilder({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<MyBookingsCubit>();
    final lang = context.locale.languageCode;

    Future<void> open(String route, String bookingId) async {
      await Navigator.of(context).pushNamed(route, arguments: bookingId);
      final current = cubit.state;
      if (current is MyBookingsSuccess) await cubit.load(current.tab);
    }

    void openExplore(BuildContext context) {
      final inShell =
          context.getInheritedWidgetOfExactType<MainShellScopeWidget>() != null;
      if (inShell) {
        MainShellScopeWidget.switchTab(
          context,
          MainShellScopeWidget.exploreTab,
        );
      } else {
        Navigator.of(context).pushNamed(AppRoutes.exploreList);
      }
    }

    Widget card(PlayerBookingSummaryModel booking, int index) {
      final canUpload = booking.allowedActions.canUploadProof;
      final rejectionReason = booking.rejectionReason?.trim();
      final isReceiptRejected =
          booking.status == BookingStatus.rejected ||
          ((booking.status == BookingStatus.expired ||
                  booking.status == BookingStatus.cancelled) &&
              (rejectionReason?.isNotEmpty ?? false));
      return FadeSlideInWidget(
        index: index,
        child: BookingCardWidget(
          imageUrl: booking.venueCoverPhotoUrl,
          venueName: booking.venueName ?? '',
          pitchName: booking.pitchName ?? '',
          dateTime:
              '${CairoTime.dayAndTime(booking.startAt, lang)} – ${CairoTime.time(booking.endAt, lang)}',
          bookingCode: booking.reference,
          status: isReceiptRejected
              ? BookingCardTone.rejected
              : BookingStatusStyle.tone(booking.status),
          statusText: isReceiptRejected
              ? 'booking.receipt_rejected'.tr(context: context)
              : BookingStatusStyle.labelKey(
                  booking.status,
                ).tr(context: context),
          depositRowText: isReceiptRejected
              ? 'booking.deposit_required_label'.tr(context: context)
              : 'booking.deposit_receipt'.tr(context: context),
          depositAmount: 'common.price_egp'.tr(
            context: context,
            args: [booking.depositAmount.round().toLocalizedDigits(lang)],
          ),
          noteText: isReceiptRejected
              ? rejectionReason == null || rejectionReason.isEmpty
                    ? 'booking.details.rejected_fallback'.tr(context: context)
                    : 'booking.list.receipt_rejection_note'.tr(
                        context: context,
                        args: [rejectionReason],
                      )
              : null,
          primaryActionText: canUpload
              ? (isReceiptRejected
                    ? 'booking.details.reupload_receipt'.tr(context: context)
                    : 'booking.upload.cta'.tr(context: context))
              : null,
          onPrimaryAction: canUpload
              ? () => open(AppRoutes.uploadProof, booking.id)
              : null,
          secondaryActionText: 'booking.list.details'.tr(context: context),
          onSecondaryAction: () => open(AppRoutes.bookingDetails, booking.id),
          onTap: () => open(AppRoutes.bookingDetails, booking.id),
        ),
      );
    }

    return BlocBuilder<MyBookingsCubit, MyBookingsState>(
      builder: (context, state) {
        return StateSwitcherWidget(
          stateKey: state.runtimeType,
          child: switch (state) {
            MyBookingsSuccess(:final items, :final tab) when items.isEmpty =>
              CustomStateWidget(
                icon: Icon(switch (tab) {
                  MyBookingsTab.upcoming => AppIcons.eventAvailableRounded,
                  MyBookingsTab.pending => AppIcons.hourglassTopRounded,
                  MyBookingsTab.completed => AppIcons.sportsSoccerRounded,
                  MyBookingsTab.cancelled => AppIcons.eventBusyRounded,
                }),
                title: 'booking.list.empty_${tab.name}'.tr(context: context),
                description: 'booking.list.empty_desc_${tab.name}'.tr(
                  context: context,
                ),
                actionText: tab == MyBookingsTab.cancelled
                    ? null
                    : 'booking.list.empty_cta'.tr(context: context),
                onActionTap: () => openExplore(context),
              ),
            MyBookingsSuccess(:final items, :final hasMore, :final tab) =>
              BallRefreshIndicator(
                onRefresh: () => cubit.load(tab),
                child: NotificationListener<ScrollNotification>(
                  onNotification: (scroll) {
                    if (hasMore && scroll.metrics.extentAfter < 300) {
                      cubit.loadMore();
                    }
                    return false;
                  },
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    padding: EdgeInsets.fromLTRB(
                      16.r,
                      16.r,
                      16.r,
                      16.r + MediaQuery.paddingOf(context).bottom,
                    ),
                    itemCount: items.length + (hasMore ? 1 : 0),
                    separatorBuilder: (_, _) => hSpace(12),
                    itemBuilder: (context, index) => index == items.length
                        ? const ShimmerListSkeletonWidget(
                            itemHeight: 140,
                            itemCount: 1,
                            padding: EdgeInsets.zero,
                          )
                        : card(items[index], index),
                  ),
                ),
              ),
            MyBookingsError(:final message, :final tab) => CustomStateWidget(
              title: message.tr(context: context),
              description: '',
              actionText: 'common.retry'.tr(context: context),
              onActionTap: () => cubit.load(tab),
            ),
            _ => const ShimmerListSkeletonWidget(itemHeight: 160, itemCount: 3),
          },
        );
      },
    );
  }
}
