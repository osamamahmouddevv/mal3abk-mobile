import '../../../../core/animations/ball_refresh_indicator.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/custom_app_bar_widget.dart';
import '../../../../core/widgets/custom_card_widget.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/shimmer_list_skeleton_widget.dart';
import '../../data/models/support_ticket_model.dart';
import '../cubit/support_tickets_cubit.dart';
import '../../../../core/styles/app_icons.dart';

class SupportTicketsScreen extends StatefulWidget {
  const SupportTicketsScreen({super.key});

  @override
  State<SupportTicketsScreen> createState() => _SupportTicketsScreenState();
}

class _SupportTicketsScreenState extends State<SupportTicketsScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 180) {
      context.read<SupportTicketsCubit>().loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: CustomAppBarWidget(
        title: 'support.tickets.title'.tr(context: context),
        actions: [
          IconButton(
            tooltip: 'support.tickets.new'.tr(context: context),
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.supportNewTicket),
            icon: const Icon(AppIcons.addCommentOutlined),
            color: AppColors.brandNavy,
          ),
        ],
      ),
      body: BlocBuilder<SupportTicketsCubit, SupportTicketsState>(
        builder: (context, state) {
          if (state.isLoading && state.items.isEmpty) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: ShimmerListSkeletonWidget(itemHeight: 106, itemCount: 5),
            );
          }

          if (state.error != null && state.items.isEmpty) {
            return _ErrorState(
              message: state.error!,
              onRetry: context.read<SupportTicketsCubit>().load,
            );
          }

          return BallRefreshIndicator(
            onRefresh: context.read<SupportTicketsCubit>().load,
            child: ListView(
              controller: _scrollController,
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
              children: [
                Text(
                  'support.tickets.subtitle'.tr(context: context),
                  style: AppTextStyles.font13Regular,
                ),
                hSpace(14),
                if (state.items.isEmpty)
                  _EmptyState(
                    onCreate: () => Navigator.of(
                      context,
                    ).pushNamed(AppRoutes.supportNewTicket),
                  )
                else
                  for (final ticket in state.items)
                    _TicketCard(
                      ticket: ticket,
                      onTap: () => Navigator.of(context).pushNamed(
                        AppRoutes.supportTicketThread,
                        arguments: ticket.id,
                      ),
                    ),
                if (state.isLoadingMore)
                  const Padding(
                    padding: EdgeInsets.only(top: 12),
                    child: ShimmerListSkeletonWidget(
                      itemHeight: 94,
                      itemCount: 1,
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _TicketCard extends StatelessWidget {
  const _TicketCard({required this.ticket, required this.onTap});

  final SupportTicketSummaryModel ticket;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final status = 'support.status.${ticket.status}'.tr(context: context);
    return CustomCardWidget(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(14.w),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 42.r,
            height: 42.r,
            decoration: BoxDecoration(
              color: AppColors.lightSurface,
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: const Icon(
              AppIcons.supportAgentRounded,
              color: AppColors.brandNavy,
            ),
          ),
          vSpace(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ticket.subject,
                  style: AppTextStyles.font15Bold,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                hSpace(5),
                Text(
                  '${ticket.number} · ${'support.categories.${ticket.category}'.tr(context: context)}',
                  style: AppTextStyles.font12Regular,
                ),
                hSpace(5),
                Text(
                  DateFormat(
                    'dd/MM/yyyy · HH:mm',
                  ).format(ticket.lastActivityAtUtc.toLocal()),
                  style: AppTextStyles.font11Regular,
                ),
              ],
            ),
          ),
          hSpace(8),
          _StatusChip(text: status, status: ticket.status),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.text, required this.status});

  final String text;
  final String status;

  @override
  Widget build(BuildContext context) {
    final resolved = switch (status) {
      'Resolved' || 'Closed' => (AppColors.successLight, AppColors.successText),
      'WaitingOnRequester' => (AppColors.goldLight, AppColors.goldDark),
      _ => (AppColors.lightSurface, AppColors.brandNavy),
    };
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: resolved.$1,
        borderRadius: BorderRadius.circular(999.r),
      ),
      child: Text(
        text,
        style: AppTextStyles.font11Bold.copyWith(color: resolved.$2),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return CustomCardWidget(
      padding: EdgeInsets.all(24.w),
      child: Column(
        children: [
          Icon(AppIcons.forumOutlined, size: 44.r, color: AppColors.brandNavy),
          hSpace(12),
          Text(
            'support.tickets.empty_title'.tr(context: context),
            style: AppTextStyles.font16Bold,
            textAlign: TextAlign.center,
          ),
          hSpace(6),
          Text(
            'support.tickets.empty_body'.tr(context: context),
            style: AppTextStyles.font13Regular,
            textAlign: TextAlign.center,
          ),
          hSpace(16),
          CustomButton(
            text: 'support.tickets.new'.tr(context: context),
            onTap: onCreate,
            height: 48,
            width: double.infinity,
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              style: AppTextStyles.font14Regular,
              textAlign: TextAlign.center,
            ),
            hSpace(14),
            CustomButton(
              text: 'common.retry'.tr(context: context),
              onTap: onRetry,
              width: 160.w,
              height: 46,
            ),
          ],
        ),
      ),
    );
  }
}
