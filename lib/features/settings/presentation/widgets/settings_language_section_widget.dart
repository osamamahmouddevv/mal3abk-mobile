import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/styles/app_colors.dart';
import '../cubit/account_action_cubit.dart';

class SettingsLanguageSectionWidget extends StatelessWidget {
  const SettingsLanguageSectionWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final current = context.locale.languageCode;

    Future<void> select(String code) async {
      if (code == current) return;
      HapticFeedback.selectionClick();
      final cubit = context.read<AccountActionCubit>();
      await context.setLocale(Locale(code));
      await cubit.changeLanguage(code);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'settings.language_section'.tr(context: context),
          style: AppTextStyles.font12SemiBold.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        hSpace(8),
        Row(
          spacing: 8.w,
          children: [
            for (final code in ['ar', 'en'])
              Expanded(
                child: SizedBox(
                  height: 48.h,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: current == code
                          ? AppColors.brandNavy
                          : AppColors.white,
                      foregroundColor: current == code
                          ? AppColors.white
                          : AppColors.brandNavy,
                      side: BorderSide(
                        color: current == code
                            ? AppColors.brandNavy
                            : AppColors.border,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      textStyle: AppTextStyles.font14SemiBold,
                    ),
                    onPressed: () => select(code),
                    child: Text(
                      (code == 'ar' ? 'common.arabic' : 'common.english').tr(
                        context: context,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
