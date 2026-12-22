import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/utils/cairo_time.dart';
import '../../data/models/chat_message_model.dart';
import 'chat_message_actions_sheet.dart';
import 'chat_reaction_picker_widget.dart';
import 'chat_reply_preview_widget.dart';
import '../../../../core/styles/app_icons.dart';

class ChatMessageBubble extends StatelessWidget {
  const ChatMessageBubble({
    required this.message,
    required this.locale,
    required this.onAction,
    this.replyMessage,
    this.onReplyPreviewTap,
    this.isHighlighted = false,
    super.key,
  });

  final ChatMessageModel message;
  final ChatMessageModel? replyMessage;
  final String locale;
  final ValueChanged<ChatMessageAction> onAction;
  final VoidCallback? onReplyPreviewTap;
  final bool isHighlighted;

  @override
  Widget build(BuildContext context) {
    final isMine = message.isMine;
    final bubbleColor = isMine ? AppColors.brandNavy : AppColors.white;
    final textColor = isMine ? AppColors.textWhite : AppColors.textPrimary;
    final mutedColor = isMine ? AppColors.onNavyMuted : AppColors.textSecondary;

    return Align(
      alignment: isMine
          ? AlignmentDirectional.centerStart
          : AlignmentDirectional.centerEnd,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onLongPress: () async {
          final action = await ChatMessageActionsSheet.show(context, message);
          if (action != null && context.mounted) onAction(action);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          constraints: BoxConstraints(maxWidth: 312.w),
          margin: EdgeInsets.only(bottom: 10.h),
          padding: EdgeInsets.fromLTRB(14.w, 11.h, 14.w, 9.h),
          decoration: BoxDecoration(
            color: bubbleColor,
            borderRadius: BorderRadiusDirectional.only(
              topStart: Radius.circular(19.r),
              topEnd: Radius.circular(19.r),
              bottomStart: Radius.circular(isMine ? 5.r : 19.r),
              bottomEnd: Radius.circular(isMine ? 19.r : 5.r),
            ),
            border: isHighlighted
                ? Border.all(color: AppColors.accentGold, width: 2.w)
                : null,
            boxShadow: [
              const BoxShadow(
                color: AppColors.navyShadow12,
                blurRadius: 16,
                offset: Offset(0, 6),
              ),
              if (isHighlighted)
                BoxShadow(
                  color: AppColors.accentGold.withValues(alpha: .38),
                  blurRadius: 20,
                  spreadRadius: 1,
                ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!isMine)
                Padding(
                  padding: EdgeInsets.only(bottom: 3.h),
                  child: Text(
                    message.senderName ?? 'chat.player_fallback'.tr(),
                    style: AppTextStyles.font12SemiBold.copyWith(
                      color: AppColors.brandNavy,
                    ),
                  ),
                ),
              if (replyMessage != null)
                ChatReplyPreviewWidget(
                  message: replyMessage!,
                  isMine: isMine,
                  onTap: onReplyPreviewTap ?? () {},
                ),
              Text.rich(_messageSpan(textColor), textAlign: TextAlign.start),
              SizedBox(height: 4.h),
              Row(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  ChatReactionsRow(
                    reactions: [
                      for (final item in message.reactions)
                        (
                          reaction: item.reaction,
                          count: item.count,
                          reactedByMe: item.reactedByMe,
                        ),
                    ],
                  ),
                  Flexible(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            CairoTime.dayAndTime(message.createdAtUtc, locale),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.font10Regular.copyWith(
                              color: mutedColor,
                            ),
                          ),
                        ),
                        if (isMine) ...[
                          SizedBox(width: 5.w),
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () =>
                                onAction(const ChatMessageAction.seenBy()),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  AppIcons.doneAllRounded,
                                  size: 14.r,
                                  color: message.seenCount > 0
                                      ? const Color(0xFF38BDF8)
                                      : mutedColor,
                                ),
                                if (message.seenCount > 0) ...[
                                  SizedBox(width: 2.w),
                                  Text(
                                    '${message.seenCount}',
                                    style: AppTextStyles.font10Regular.copyWith(
                                      color: const Color(0xFF38BDF8),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  TextSpan _messageSpan(Color textColor) {
    final parts = RegExp(r'(@[^\s@]+)').allMatches(message.body);
    if (parts.isEmpty) {
      return TextSpan(
        text: message.body,
        style: AppTextStyles.font15Regular.copyWith(color: textColor),
      );
    }

    final children = <TextSpan>[];
    var cursor = 0;
    for (final part in parts) {
      if (part.start > cursor) {
        children.add(
          TextSpan(
            text: message.body.substring(cursor, part.start),
            style: AppTextStyles.font15Regular.copyWith(color: textColor),
          ),
        );
      }
      children.add(
        TextSpan(
          text: part.group(0),
          style: AppTextStyles.font15SemiBold.copyWith(
            color: message.isMine ? AppColors.accentGold : AppColors.brandRed,
          ),
        ),
      );
      cursor = part.end;
    }
    if (cursor < message.body.length) {
      children.add(
        TextSpan(
          text: message.body.substring(cursor),
          style: AppTextStyles.font15Regular.copyWith(color: textColor),
        ),
      );
    }
    return TextSpan(children: children);
  }
}
