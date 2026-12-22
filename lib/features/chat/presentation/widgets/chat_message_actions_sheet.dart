import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../data/models/chat_message_model.dart';
import 'chat_reaction_picker_widget.dart';
import '../../../../core/styles/app_icons.dart';

enum ChatMessageActionType { reaction, reply, report, seenBy }

class ChatMessageAction {
  const ChatMessageAction.reaction(String value)
    : type = ChatMessageActionType.reaction,
      reaction = value;
  const ChatMessageAction.reply()
    : type = ChatMessageActionType.reply,
      reaction = null;
  const ChatMessageAction.report()
    : type = ChatMessageActionType.report,
      reaction = null;
  const ChatMessageAction.seenBy()
    : type = ChatMessageActionType.seenBy,
      reaction = null;

  final ChatMessageActionType type;
  final String? reaction;
}

class ChatMessageActionsSheet extends StatelessWidget {
  const ChatMessageActionsSheet({required this.message, super.key});

  final ChatMessageModel message;

  static Future<ChatMessageAction?> show(
    BuildContext context,
    ChatMessageModel message,
  ) => showModalBottomSheet<ChatMessageAction>(
    context: context,
    showDragHandle: true,
    backgroundColor: Colors.transparent,
    builder: (_) => ChatMessageActionsSheet(message: message),
  );

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Material(
      color: AppColors.white,
      borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 14.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                message.senderName ?? 'chat.message_fallback'.tr(),
                style: AppTextStyles.font15SemiBold,
              ),
            ),
            SizedBox(height: 5.h),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                message.body,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.font13Regular,
              ),
            ),
            SizedBox(height: 13.h),
            SizedBox(
              height: 52.h,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: ChatReactionPickerWidget.reactions.length,
                separatorBuilder: (_, index) => SizedBox(width: 7.w),
                itemBuilder: (_, index) {
                  final reaction = ChatReactionPickerWidget.reactions[index];
                  return InkWell(
                    borderRadius: BorderRadius.circular(18.r),
                    onTap: () => Navigator.of(
                      context,
                    ).pop(ChatMessageAction.reaction(reaction)),
                    child: Ink(
                      width: 52.w,
                      decoration: BoxDecoration(
                        color: AppColors.pageBackground,
                        borderRadius: BorderRadius.circular(18.r),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Center(
                        child: Text(
                          reaction,
                          style: TextStyle(fontSize: 26.sp),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: 8.h),
            const Divider(height: 1),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(
                AppIcons.replyRounded,
                color: AppColors.brandNavy,
              ),
              title: Text(
                'chat.reply'.tr(),
                style: AppTextStyles.font14SemiBold,
              ),
              onTap: () =>
                  Navigator.of(context).pop(const ChatMessageAction.reply()),
            ),
            if (message.isMine)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  AppIcons.doneAllRounded,
                  color: Color(0xFF0284C7),
                ),
                title: Text(
                  message.seenCount > 0
                      ? 'chat.seen_by_count'.tr(
                          namedArgs: {'count': '${message.seenCount}'},
                        )
                      : 'chat.seen_by'.tr(),
                  style: AppTextStyles.font14SemiBold,
                ),
                onTap: () =>
                    Navigator.of(context).pop(const ChatMessageAction.seenBy()),
              ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(
                AppIcons.flagOutlined,
                color: AppColors.brandRed,
              ),
              title: Text(
                'chat.report_message'.tr(),
                style: AppTextStyles.font14SemiBold,
              ),
              onTap: () =>
                  Navigator.of(context).pop(const ChatMessageAction.report()),
            ),
          ],
        ),
      ),
    ),
  );
}
