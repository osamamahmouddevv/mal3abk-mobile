import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/custom_app_bar_widget.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_card_widget.dart';
import '../../../../core/widgets/custom_text_form_field.dart';
import '../../../../core/widgets/shimmer_list_skeleton_widget.dart';
import '../cubit/support_tickets_cubit.dart';
import '../../../../core/styles/app_icons.dart';

class SupportTicketThreadScreen extends StatefulWidget {
  const SupportTicketThreadScreen({required this.ticketId, super.key});

  final String ticketId;

  @override
  State<SupportTicketThreadScreen> createState() =>
      _SupportTicketThreadScreenState();
}

class _SupportTicketThreadScreenState extends State<SupportTicketThreadScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _reply() async {
    final message = _controller.text.trim();
    if (message.isEmpty) return;
    await context.read<SupportTicketsCubit>().reply(message);
    if (mounted && context.read<SupportTicketsCubit>().state.error == null) {
      _controller.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: CustomAppBarWidget(
        title: 'support.thread.title'.tr(context: context),
      ),
      body: BlocBuilder<SupportTicketsCubit, SupportTicketsState>(
        builder: (context, state) {
          final detail = state.detail;
          if (state.isLoading || detail == null) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: ShimmerListSkeletonWidget(itemHeight: 100, itemCount: 5),
            );
          }
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
                  children: [
                    CustomCardWidget(
                      padding: EdgeInsets.all(14.w),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  detail.ticket.subject,
                                  style: AppTextStyles.font15Bold,
                                ),
                                hSpace(5),
                                Text(
                                  '${detail.ticket.number} · ${'support.status.${detail.ticket.status}'.tr(context: context)}',
                                  style: AppTextStyles.font12Regular,
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            detail.ticket.status == 'Closed'
                                ? AppIcons.lockOutline
                                : AppIcons.supportAgentRounded,
                            color: AppColors.brandNavy,
                          ),
                        ],
                      ),
                    ),
                    hSpace(14),
                    for (final message in detail.messages)
                      Align(
                        alignment: message.authorKind == 'Requester'
                            ? AlignmentDirectional.centerEnd
                            : AlignmentDirectional.centerStart,
                        child: Container(
                          constraints: BoxConstraints(maxWidth: 300.w),
                          margin: EdgeInsets.only(bottom: 10.h),
                          padding: EdgeInsets.all(13.w),
                          decoration: BoxDecoration(
                            color: message.authorKind == 'Requester'
                                ? AppColors.brandNavy
                                : AppColors.white,
                            borderRadius: BorderRadius.circular(16.r),
                            border: Border.all(color: AppColors.borderCard),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                message.body,
                                style: AppTextStyles.font14Regular.copyWith(
                                  color: message.authorKind == 'Requester'
                                      ? AppColors.white
                                      : AppColors.textPrimary,
                                ),
                              ),
                              hSpace(5),
                              Text(
                                DateFormat(
                                  'dd/MM · HH:mm',
                                ).format(message.createdAtUtc.toLocal()),
                                style: AppTextStyles.font10Regular.copyWith(
                                  color: message.authorKind == 'Requester'
                                      ? AppColors.onNavyMuted
                                      : AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (detail.resolutionReason != null)
                      CustomCardWidget(
                        backgroundColor: AppColors.successLight,
                        child: Text(
                          '${'support.thread.resolution'.tr(context: context)} ${detail.resolutionReason}',
                          style: AppTextStyles.font13Regular.copyWith(
                            color: AppColors.successText,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (detail.ticket.status != 'Closed')
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: CustomTextFormField(
                            controller: _controller,
                            hintText: 'support.thread.reply_hint'.tr(
                              context: context,
                            ),
                            maxLines: 4,
                            minLines: 1,
                            textInputAction: TextInputAction.newline,
                          ),
                        ),
                        vSpace(8),
                        CustomButton(
                          text: 'support.thread.send'.tr(context: context),
                          onTap: _reply,
                          isLoading: state.isSubmitting,
                          enabled: !state.isSubmitting,
                          width: 92.w,
                          height: 52,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
