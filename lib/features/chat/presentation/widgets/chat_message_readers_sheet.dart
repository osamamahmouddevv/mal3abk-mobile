import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/utils/cairo_time.dart';
import '../../../../core/widgets/mal3abak_loading_widget.dart';
import '../../data/apis/chat_api_service.dart';
import '../../data/models/chat_message_model.dart';
import '../../../../core/styles/app_icons.dart';

class ChatMessageReadersSheet extends StatelessWidget {
  const ChatMessageReadersSheet({
    required this.api,
    required this.message,
    super.key,
  });

  final ChatApiService api;
  final ChatMessageModel message;

  static Future<void> show(
    BuildContext context, {
    required ChatApiService api,
    required ChatMessageModel message,
  }) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    backgroundColor: Colors.transparent,
    builder: (_) => ChatMessageReadersSheet(api: api, message: message),
  );

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    return SafeArea(
      child: Material(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 18.h),
          child: FutureBuilder<ChatMessageReadersModel>(
            future: api.getMessageReaders(message.id),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return SizedBox(
                  height: 180.h,
                  child: const Center(child: Mal3abakLoadingWidget()),
                );
              }

              if (snapshot.hasError || !snapshot.hasData) {
                return SizedBox(
                  height: 140.h,
                  child: Center(
                    child: Text(
                      'chat.readers_load_failed'.tr(),
                      style: AppTextStyles.font14Regular.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                );
              }

              final data = snapshot.data!;
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        AppIcons.doneAllRounded,
                        color: Color(0xFF38BDF8),
                        size: 20,
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        'chat.readers_title'.tr(
                          namedArgs: {'count': '${data.totalCount}'},
                        ),
                        style: AppTextStyles.font16Bold,
                      ),
                    ],
                  ),
                  SizedBox(height: 10.h),
                  const Divider(height: 1),
                  if (data.readers.isEmpty)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 28.h),
                      child: Center(
                        child: Text(
                          'chat.readers_empty'.tr(),
                          style: AppTextStyles.font14Regular.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    )
                  else
                    ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: 280.h),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: data.readers.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (_, index) {
                          final reader = data.readers[index];
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: CircleAvatar(
                              radius: 17.r,
                              backgroundColor: AppColors.brandNavy.withValues(
                                alpha: 0.1,
                              ),
                              child: Text(
                                reader.displayName.isNotEmpty
                                    ? reader.displayName.characters.first
                                    : 'chat.reader_initial'.tr(),
                                style: AppTextStyles.font13SemiBold.copyWith(
                                  color: AppColors.brandNavy,
                                ),
                              ),
                            ),
                            title: Text(
                              reader.displayName.isEmpty
                                  ? 'chat.player_fallback'.tr()
                                  : reader.displayName,
                              style: AppTextStyles.font14SemiBold,
                            ),
                            trailing: Text(
                              CairoTime.dayAndTime(reader.seenAtUtc, locale),
                              style: AppTextStyles.font12Regular.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
