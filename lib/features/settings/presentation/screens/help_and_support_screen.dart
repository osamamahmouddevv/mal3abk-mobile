import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/custom_app_bar_widget.dart';
import '../../../../core/widgets/custom_card_widget.dart';
import '../../../../core/widgets/custom_button.dart';
import '../widgets/faq_item_widget.dart';

class HelpAndSupportScreen extends StatelessWidget {
  const HelpAndSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: CustomAppBarWidget(
        title: 'settings.help_and_support.title'.tr(context: context),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'settings.help_and_support.faq_title'.tr(context: context),
                style: AppTextStyles.font15Bold,
              ),
              hSpace(10),
              CustomCardWidget(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    FaqItemWidget(
                      question: 'settings.help_and_support.faq1_q'.tr(
                        context: context,
                      ),
                      answer: 'settings.help_and_support.faq1_a'.tr(
                        context: context,
                      ),
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    FaqItemWidget(
                      question: 'settings.help_and_support.faq2_q'.tr(
                        context: context,
                      ),
                      answer: 'settings.help_and_support.faq2_a'.tr(
                        context: context,
                      ),
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    FaqItemWidget(
                      question: 'settings.help_and_support.faq3_q'.tr(
                        context: context,
                      ),
                      answer: 'settings.help_and_support.faq3_a'.tr(
                        context: context,
                      ),
                    ),
                  ],
                ),
              ),
              hSpace(18),
              CustomButton(
                text: 'settings.help_and_support.open_tickets'.tr(
                  context: context,
                ),
                onTap: () =>
                    Navigator.of(context).pushNamed(AppRoutes.supportTickets),
                width: double.infinity,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
