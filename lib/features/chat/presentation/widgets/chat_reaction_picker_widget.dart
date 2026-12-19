import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';

class ChatReactionPickerWidget extends StatelessWidget {
  const ChatReactionPickerWidget({super.key});

  static const reactions = ['👍', '❤️', '😂', '😮', '😢', '🙏'];

  static Future<String?> show(BuildContext context) {
    if (!context.mounted) return Future.value();
    final navigator = Navigator.of(context);
    if (!navigator.mounted) return Future.value();

    return showModalBottomSheet<String>(
      context: navigator.context,
      showDragHandle: true,
      useRootNavigator: false,
      backgroundColor: Colors.transparent,
      builder: (_) => const ChatReactionPickerWidget(),
    );
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Material(
      color: AppColors.white,
      borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
      child: Padding(
        padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 18.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'chat.choose_reaction'.tr(),
              style: AppTextStyles.font16SemiBold,
            ),
            SizedBox(height: 14.h),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12.w,
              runSpacing: 10.h,
              children: [
                for (final reaction in reactions)
                  InkWell(
                    borderRadius: BorderRadius.circular(22.r),
                    onTap: () => Navigator.of(context).pop(reaction),
                    child: Ink(
                      width: 56.w,
                      height: 56.w,
                      decoration: BoxDecoration(
                        color: AppColors.pageBackground,
                        borderRadius: BorderRadius.circular(22.r),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Center(
                        child: Text(
                          reaction,
                          style: TextStyle(fontSize: 28.sp),
                        ),
                      ),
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
