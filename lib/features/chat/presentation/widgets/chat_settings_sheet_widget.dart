import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/custom_button.dart';
import '../cubit/global_chat_cubit.dart';
import '../cubit/team_chat_cubit.dart';
import '../screens/chat_settings_args.dart';
import 'chat_settings_notifications_widget.dart';
import 'chat_settings_policy_card_widget.dart';

class ChatSettingsSheetWidget extends StatelessWidget {
  const ChatSettingsSheetWidget({required this.args, super.key});

  final ChatSettingsArgs args;

  static Future<void> show({
    required BuildContext context,
    required ChatSettingsArgs args,
  }) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.transparent,
    barrierColor: AppColors.brandNavy.withValues(alpha: 0.48),
    builder: (_) => args.isGlobal
        ? BlocProvider.value(
            value: context.read<GlobalChatCubit>(),
            child: ChatSettingsSheetWidget(args: args),
          )
        : BlocProvider.value(
            value: context.read<TeamChatCubit>(),
            child: ChatSettingsSheetWidget(args: args),
          ),
  );

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Material(
      color: AppColors.white,
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.78,
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            16.w,
            10.h,
            16.w,
            MediaQuery.viewInsetsOf(context).bottom + 16.h,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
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
                'chat.settings_title'.tr(context: context),
                style: AppTextStyles.font18Bold,
                textAlign: TextAlign.start,
              ),
              hSpace(14),
              Text(
                'chat.settings_notifications_title'.tr(context: context),
                style: AppTextStyles.font14SemiBold,
                textAlign: TextAlign.start,
              ),
              hSpace(8),
              ChatSettingsNotificationsWidget(args: args),
              hSpace(10),
              Text(
                'chat.settings_policies_title'.tr(context: context),
                style: AppTextStyles.font13SemiBold,
                textAlign: TextAlign.start,
              ),
              hSpace(6),
              const ChatSettingsPolicyCardWidget(),
              hSpace(12),
              CustomButton(
                text: 'chat.settings_done'.tr(context: context),
                onTap: () => Navigator.of(context).pop(),
                type: CustomButtonType.secondary,
                width: double.infinity,
                height: 48.h,
                borderRadius: 14,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
