// The chat composer contains runtime styling values from ScreenUtil/theme.
// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';
import 'dart:async';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/utils/cairo_time.dart';
import '../cubit/global_chat_cubit.dart';
import '../widgets/chat_composer.dart';
import '../widgets/chat_loading_skeleton_widget.dart';
import 'team_chat_screen.dart';
import 'chat_settings_screen.dart';
import '../widgets/chat_reaction_picker_widget.dart';
import '../widgets/chat_typing_indicator_widget.dart';
import '../../../../core/routes/routes.dart';

class GlobalChatScreen extends StatefulWidget {
  const GlobalChatScreen({super.key});

  @override
  State<GlobalChatScreen> createState() => _GlobalChatScreenState();
}

class _GlobalChatScreenState extends State<GlobalChatScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  late final GlobalChatCubit _chatCubit;
  Timer? _typingTimer;
  bool _loadingOlderRequest = false;

  @override
  void initState() {
    super.initState();
    _chatCubit = context.read<GlobalChatCubit>();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels <= 80 && !_loadingOlderRequest) {
        _loadingOlderRequest = true;
        _chatCubit.loadOlder().whenComplete(() {
          _loadingOlderRequest = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _typingTimer?.cancel();
    _chatCubit.setTyping(false);
    _scrollController.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.pageBackground,
    appBar: AppBar(
      title: Text('المحادثة العامة', style: AppTextStyles.font18SemiBold),
      centerTitle: true,
      backgroundColor: AppColors.pageBackground,
      elevation: 0,
      scrolledUnderElevation: 0,
      actions: [
        IconButton(
          tooltip: 'إعدادات الشات',
          onPressed: () => Navigator.pushNamed(
            context,
            AppRoutes.chatSettings,
            arguments: const ChatSettingsArgs.global(),
          ),
          icon: const Icon(Icons.settings_outlined),
        ),
      ],
    ),
    body: Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 8.h),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: AppColors.goldLight,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.verified_user_outlined,
                  color: AppColors.goldDark,
                  size: 20.w,
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    'احترم الجميع. الرسائل المخالفة يتم حذفها ومراجعتها.',
                    style: AppTextStyles.font13Regular,
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: BlocBuilder<GlobalChatCubit, GlobalChatState>(
            builder: (context, state) {
              if (state.isLoading) {
                return const ChatLoadingSkeletonWidget();
              }
              if (state.messages.isEmpty) {
                return const ChatEmptyState(
                  title: 'المحادثة لسه فاضية',
                  subtitle: 'ابدأ موضوع مفيد مع لاعبين ملعبك في كل مصر.',
                );
              }
              return ListView.builder(
                controller: _scrollController,
                padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 18.h),
                itemCount:
                    state.messages.length + (state.isLoadingMore ? 1 : 0),
                itemBuilder: (messageContext, index) {
                  if (state.isLoadingMore && index == 0) {
                    return Padding(
                      padding: EdgeInsets.only(bottom: 10.h),
                      child: Center(
                        child: SizedBox(
                          width: 20.r,
                          height: 20.r,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        ),
                      ),
                    );
                  }
                  final message =
                      state.messages[index - (state.isLoadingMore ? 1 : 0)];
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
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onLongPress: () async {
                        final reaction = await ChatReactionPickerWidget.show(
                          messageContext,
                          navigatorContext: context,
                        );
                        if (reaction != null && context.mounted) {
                          await context.read<GlobalChatCubit>().toggleReaction(
                            message,
                            reaction,
                          );
                        }
                      },
                      child: Align(
                        alignment: message.isMine
                            ? AlignmentDirectional.centerEnd
                            : AlignmentDirectional.centerStart,
                        child: Container(
                          constraints: BoxConstraints(maxWidth: 300.w),
                          margin: EdgeInsets.only(bottom: 10.h),
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 12.h,
                          ),
                          decoration: BoxDecoration(
                            color: message.isMine
                                ? AppColors.brandNavy
                                : AppColors.white,
                            borderRadius: BorderRadiusDirectional.only(
                              topStart: Radius.circular(18.r),
                              topEnd: Radius.circular(18.r),
                              bottomEnd: Radius.circular(18.r),
                              bottomStart: Radius.circular(5.r),
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: AppColors.navyShadow12,
                                blurRadius: 16,
                                offset: Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                message.senderName ?? 'لاعب',
                                style: AppTextStyles.font12SemiBold.copyWith(
                                  color: message.isMine
                                      ? AppColors.white60
                                      : AppColors.brandNavy,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                message.body,
                                style: AppTextStyles.font15Regular.copyWith(
                                  color: message.isMine
                                      ? AppColors.textWhite
                                      : AppColors.textPrimary,
                                ),
                              ),
                              Align(
                                alignment: AlignmentDirectional.centerEnd,
                                child: Text(
                                  CairoTime.dayAndTime(
                                    message.createdAtUtc,
                                    context.locale.languageCode,
                                  ),
                                  style: AppTextStyles.font11Regular.copyWith(
                                    color: message.isMine
                                        ? AppColors.onNavyMuted
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              ),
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
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        BlocBuilder<GlobalChatCubit, GlobalChatState>(
          buildWhen: (previous, current) =>
              previous.typingUserName != current.typingUserName,
          builder: (context, state) => state.typingUserName == null
              ? const SizedBox.shrink()
              : ChatTypingIndicatorWidget(displayName: state.typingUserName!),
        ),
        SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 14.h),
            child: ChatComposer(
              controller: _controller,
              onTextChanged: (value) {
                _typingTimer?.cancel();
                _typingTimer = Timer(const Duration(milliseconds: 250), () {
                  if (mounted) {
                    context.read<GlobalChatCubit>().setTyping(
                      value.trim().isNotEmpty,
                    );
                  }
                });
              },
              onSend: () {
                final text = _controller.text;
                _controller.clear();
                _typingTimer?.cancel();
                context.read<GlobalChatCubit>().setTyping(false);
                context.read<GlobalChatCubit>().send(text);
              },
            ),
          ),
        ),
      ],
    ),
  );
}
