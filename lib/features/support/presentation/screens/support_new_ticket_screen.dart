import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/custom_app_bar_widget.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_card_widget.dart';
import '../../../../core/widgets/custom_text_form_field.dart';
import '../cubit/support_tickets_cubit.dart';

class SupportNewTicketScreen extends StatefulWidget {
  const SupportNewTicketScreen({super.key});

  @override
  State<SupportNewTicketScreen> createState() => _SupportNewTicketScreenState();
}

class _SupportNewTicketScreenState extends State<SupportNewTicketScreen> {
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();
  String _category = 'Other';

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final subject = _subjectController.text.trim();
    final message = _messageController.text.trim();
    if (subject.isEmpty || message.isEmpty) return;
    final detail = await context.read<SupportTicketsCubit>().openTicket(
      category: _category,
      subject: subject,
      message: message,
    );
    if (!mounted || detail == null) return;
    Navigator.of(context).pushReplacementNamed(
      AppRoutes.supportTicketThread,
      arguments: detail.ticket.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: CustomAppBarWidget(
        title: 'support.new.title'.tr(context: context),
      ),
      body: BlocBuilder<SupportTicketsCubit, SupportTicketsState>(
        builder: (context, state) {
          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
            child: CustomCardWidget(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'support.new.subtitle'.tr(context: context),
                    style: AppTextStyles.font13Regular,
                  ),
                  hSpace(16),
                  Text(
                    'support.new.category'.tr(context: context),
                    style: AppTextStyles.font14SemiBold,
                  ),
                  hSpace(8),
                  DropdownButtonFormField<String>(
                    initialValue: _category,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: AppColors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: const BorderSide(
                          color: AppColors.borderInput,
                        ),
                      ),
                    ),
                    items: [
                      for (final category in const [
                        'Booking',
                        'Deposit',
                        'Refund',
                        'Account',
                        'TeamMatchDispute',
                        'Subscription',
                        'Other',
                      ])
                        DropdownMenuItem(
                          value: category,
                          child: Text(
                            'support.categories.$category'.tr(context: context),
                          ),
                        ),
                    ],
                    onChanged: (value) =>
                        setState(() => _category = value ?? 'Other'),
                  ),
                  hSpace(14),
                  CustomTextFormField(
                    controller: _subjectController,
                    labelText: 'support.new.subject'.tr(context: context),
                    hintText: 'support.new.subject_hint'.tr(context: context),
                    textInputAction: TextInputAction.next,
                  ),
                  hSpace(14),
                  CustomTextFormField(
                    controller: _messageController,
                    labelText: 'support.new.message'.tr(context: context),
                    hintText: 'support.new.message_hint'.tr(context: context),
                    minLines: 5,
                    maxLines: 8,
                    textInputAction: TextInputAction.newline,
                  ),
                  if (state.error != null) ...[
                    hSpace(10),
                    Text(
                      state.error!,
                      style: AppTextStyles.font12Regular.copyWith(
                        color: AppColors.redText,
                      ),
                    ),
                  ],
                  hSpace(18),
                  CustomButton(
                    text: 'support.new.submit'.tr(context: context),
                    onTap: _submit,
                    isLoading: state.isSubmitting,
                    enabled: !state.isSubmitting,
                    width: double.infinity,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
