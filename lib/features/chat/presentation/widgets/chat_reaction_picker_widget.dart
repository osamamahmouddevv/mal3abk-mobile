import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/styles/app_colors.dart';

class ChatReactionPickerWidget extends StatelessWidget {
  const ChatReactionPickerWidget({super.key});

  static const reactions = ['👍', '❤️', '😂', '😮', '😢', '🙏'];

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 18.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          for (final reaction in reactions)
            InkWell(
              borderRadius: BorderRadius.circular(24.r),
              onTap: () => Navigator.of(context).pop(reaction),
              child: Padding(
                padding: EdgeInsets.all(8.w),
                child: Text(reaction, style: TextStyle(fontSize: 25.sp)),
              ),
            ),
        ],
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
