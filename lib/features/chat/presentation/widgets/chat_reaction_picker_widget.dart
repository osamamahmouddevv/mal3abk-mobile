import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/styles/app_colors.dart';

class ChatReactionPickerWidget extends StatelessWidget {
  const ChatReactionPickerWidget({super.key});

  static const reactions = ['👍', '❤️', '😂', '😮', '😢', '🙏'];

  static Future<String?> show(
    BuildContext anchorContext, {
    required BuildContext navigatorContext,
  }) {
    if (!anchorContext.mounted || !navigatorContext.mounted) {
      return Future.value();
    }
    final renderObject = anchorContext.findRenderObject();
    if (renderObject is! RenderBox) return Future.value();
    final navigator = Navigator.of(navigatorContext);
    if (!navigator.mounted) return Future.value();
    final anchorOffset = renderObject.localToGlobal(Offset.zero);
    final anchorSize = renderObject.size;

    return showGeneralDialog<String>(
      context: navigator.context,
      useRootNavigator: false,
      barrierDismissible: true,
      barrierLabel: 'اختيار التفاعل',
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (dialogContext, _, _) {
        final screenWidth = MediaQuery.sizeOf(dialogContext).width;
        const pickerWidth = 330.0;
        final left =
            (anchorOffset.dx + (anchorSize.width / 2) - (pickerWidth / 2))
                .clamp(12.0, screenWidth - pickerWidth - 12.0);
        final topAbove = anchorOffset.dy - 82.0;
        final top = topAbove < 16.0
            ? anchorOffset.dy + anchorSize.height + 12.0
            : topAbove;
        return Stack(
          children: [
            Positioned(
              left: left,
              top: top,
              child: const SizedBox(
                width: pickerWidth,
                child: ChatReactionPickerWidget(),
              ),
            ),
          ],
        );
      },
      transitionBuilder: (_, animation, _, child) => FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
        child: ScaleTransition(
          scale: Tween<double>(begin: .72, end: 1).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
          ),
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Material(
      color: Colors.white,
      elevation: 18,
      shadowColor: AppColors.brandNavy.withValues(alpha: .25),
      borderRadius: BorderRadius.circular(28.r),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 7.h),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var index = 0; index < reactions.length; index++)
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: Duration(milliseconds: 180 + index * 45),
                curve: Curves.easeOutBack,
                builder: (_, value, child) =>
                    Transform.scale(scale: value, child: child),
                child: InkWell(
                  borderRadius: BorderRadius.circular(24.r),
                  onTap: () => Navigator.of(context).pop(reactions[index]),
                  child: Padding(
                    padding: EdgeInsets.all(8.w),
                    child: Text(
                      reactions[index],
                      style: TextStyle(fontSize: 25.sp),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class ChatReactionsRow extends StatelessWidget {
  const ChatReactionsRow({required this.reactions, super.key});

  final List<({String reaction, int count, bool reactedByMe})> reactions;

  @override
  Widget build(BuildContext context) {
    if (reactions.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(top: 5.h),
      child: Wrap(
        spacing: 4.w,
        children: [
          for (final item in reactions)
            DecoratedBox(
              decoration: BoxDecoration(
                color: item.reactedByMe
                    ? AppColors.brandNavy.withValues(alpha: .12)
                    : AppColors.pageBackground,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: AppColors.navyShadow12),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.h),
                child: Text('${item.reaction} ${item.count}'),
              ),
            ),
        ],
      ),
    );
  }
}
