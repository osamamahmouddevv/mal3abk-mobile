import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/mal3abak_loading_widget.dart';
import '../../data/models/chat_message_model.dart';
import 'chat_loading_skeleton_widget.dart';
import 'chat_message_actions_sheet.dart';
import 'chat_message_bubble.dart';
import 'chat_message_swipe_reply_widget.dart';
import '../../../../core/styles/app_icons.dart';

class ChatMessageList extends StatefulWidget {
  const ChatMessageList({
    required this.messages,
    required this.isLoading,
    required this.isLoadingMore,
    required this.error,
    required this.scrollController,
    required this.locale,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.onRetry,
    required this.onAction,
    super.key,
  });

  final List<ChatMessageModel> messages;
  final bool isLoading;
  final bool isLoadingMore;
  final String? error;
  final ScrollController scrollController;
  final String locale;
  final String emptyTitle;
  final String emptySubtitle;
  final VoidCallback onRetry;
  final ValueChanged<({ChatMessageModel message, ChatMessageAction action})>
  onAction;

  @override
  ChatMessageListState createState() => ChatMessageListState();
}

class ChatMessageListState extends State<ChatMessageList> {
  final Map<String, GlobalKey> messageKeys = {};
  Timer? highlightTimer;
  String? highlightedMessageId;

  void handleReplyPreviewTap(String messageId) {
    final targetContext = messageKeys[messageId]?.currentContext;
    if (targetContext == null) return;

    Scrollable.ensureVisible(
      targetContext,
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
      alignment: .35,
    );
    highlightTimer?.cancel();
    setState(() => highlightedMessageId = messageId);
    highlightTimer = Timer(const Duration(milliseconds: 1400), () {
      if (mounted && highlightedMessageId == messageId) {
        setState(() => highlightedMessageId = null);
      }
    });
  }

  @override
  void dispose() {
    highlightTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isLoading) return const ChatLoadingSkeletonWidget();

    if (widget.messages.isEmpty && widget.error != null) {
      return _ChatErrorState(
        message: widget.error!.tr(context: context),
        onRetry: widget.onRetry,
      );
    }

    if (widget.messages.isEmpty) {
      return _ChatEmptyState(
        title: widget.emptyTitle,
        subtitle: widget.emptySubtitle,
      );
    }

    return ListView.builder(
      controller: widget.scrollController,
      reverse: true,
      padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 18.h),
      itemCount: widget.messages.length + (widget.isLoadingMore ? 1 : 0),
      itemBuilder: (messageContext, index) {
        if (widget.isLoadingMore && index == widget.messages.length) {
          return const _OlderMessagesLoading();
        }
        final message = widget.messages[widget.messages.length - 1 - index];
        final replyMessage = message.replyToMessageId == null
            ? null
            : widget.messages.cast<ChatMessageModel?>().firstWhere(
                (item) => item?.id == message.replyToMessageId,
                orElse: () => null,
              );
        final messageKey = messageKeys.putIfAbsent(message.id, GlobalKey.new);
        return TweenAnimationBuilder<double>(
          key: ValueKey(message.id),
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 360),
          curve: Curves.easeOutCubic,
          builder: (_, value, child) => Opacity(
            opacity: value,
            child: Transform.translate(
              offset: Offset(0, (1 - value) * 12.h),
              child: child,
            ),
          ),
          child: ChatMessageSwipeReplyWidget(
            key: messageKey,
            onReply: () => widget.onAction((
              message: message,
              action: const ChatMessageAction.reply(),
            )),
            child: ChatMessageBubble(
              message: message,
              replyMessage: replyMessage,
              locale: widget.locale,
              isHighlighted: message.id == highlightedMessageId,
              onReplyPreviewTap: replyMessage == null
                  ? null
                  : () => handleReplyPreviewTap(replyMessage.id),
              onAction: (action) =>
                  widget.onAction((message: message, action: action)),
            ),
          ),
        );
      },
    );
  }
}

class _OlderMessagesLoading extends StatelessWidget {
  const _OlderMessagesLoading();

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: 10.h),
    child: Center(
      child: SizedBox(
        width: 22.r,
        height: 22.r,
        child: const Mal3abakLoadingWidget(),
      ),
    ),
  );
}

class _ChatEmptyState extends StatelessWidget {
  const _ChatEmptyState({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: EdgeInsets.all(32.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72.w,
            height: 72.w,
            decoration: BoxDecoration(
              color: AppColors.brandNavy.withValues(alpha: .08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              AppIcons.forumOutlined,
              color: AppColors.brandNavy,
              size: 32.w,
            ),
          ),
          SizedBox(height: 16.h),
          Text(
            title,
            style: AppTextStyles.font17Bold,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 6.h),
          Text(
            subtitle,
            style: AppTextStyles.font14Regular,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}

class _ChatErrorState extends StatelessWidget {
  const _ChatErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: EdgeInsets.all(28.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(AppIcons.cloudOffRounded, color: AppColors.brandRed, size: 42.r),
          SizedBox(height: 12.h),
          Text(
            message,
            style: AppTextStyles.font15SemiBold,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 14.h),
          FilledButton.tonalIcon(
            onPressed: onRetry,
            icon: const Icon(AppIcons.refreshRounded),
            label: Text('common.retry'.tr()),
          ),
        ],
      ),
    ),
  );
}
