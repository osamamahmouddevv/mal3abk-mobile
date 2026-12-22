import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_icons.dart';

class ChatMessageSwipeReplyWidget extends StatefulWidget {
  const ChatMessageSwipeReplyWidget({
    required this.child,
    required this.onReply,
    super.key,
  });

  final Widget child;
  final VoidCallback onReply;

  @override
  ChatMessageSwipeReplyWidgetState createState() =>
      ChatMessageSwipeReplyWidgetState();
}

class ChatMessageSwipeReplyWidgetState
    extends State<ChatMessageSwipeReplyWidget> {
  static const double triggerDistance = 64;
  static const double maximumOffset = 92;

  double dragOffset = 0;
  bool isDragging = false;

  void handleDragUpdate(DragUpdateDetails details) {
    final nextOffset = (dragOffset + details.delta.dx).clamp(
      0.0,
      maximumOffset,
    );
    if (nextOffset == dragOffset) return;

    setState(() {
      dragOffset = nextOffset;
    });
  }

  void handleDragEnd(DragEndDetails details) {
    final shouldReply = dragOffset >= triggerDistance;
    if (shouldReply) {
      HapticFeedback.selectionClick();
      widget.onReply();
    }

    setState(() {
      dragOffset = 0;
      isDragging = false;
    });
  }

  void handleDragCancel() {
    setState(() {
      dragOffset = 0;
      isDragging = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final progress = (dragOffset / triggerDistance).clamp(0.0, 1.0);

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragStart: (_) => setState(() => isDragging = true),
      onHorizontalDragUpdate: handleDragUpdate,
      onHorizontalDragEnd: handleDragEnd,
      onHorizontalDragCancel: handleDragCancel,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: dragOffset),
        duration: isDragging
            ? Duration.zero
            : const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        builder: (context, offset, child) => Stack(
          fit: StackFit.passthrough,
          children: [
            Positioned.fill(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Padding(
                  padding: EdgeInsetsDirectional.only(start: 12.w),
                  child: Opacity(
                    opacity: progress,
                    child: Container(
                      width: 36.r,
                      height: 36.r,
                      decoration: BoxDecoration(
                        color: AppColors.brandNavy.withValues(alpha: .1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        AppIcons.replyRounded,
                        color: AppColors.brandNavy,
                        size: 20.r,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Transform.translate(offset: Offset(offset, 0), child: child),
          ],
        ),
        child: widget.child,
      ),
    );
  }
}
