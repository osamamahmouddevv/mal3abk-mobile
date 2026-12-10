// The chat composer contains runtime styling values from ScreenUtil/theme.
// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';
import 'dart:async';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/routes/routes.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/utils/cairo_time.dart';
import '../cubit/team_chat_cubit.dart';
import 'chat_settings_screen.dart';
import '../widgets/chat_composer.dart';
import '../widgets/chat_loading_skeleton_widget.dart';
import '../widgets/chat_reaction_picker_widget.dart';
import '../widgets/chat_typing_indicator_widget.dart';

class TeamChatScreen extends StatefulWidget {
  const TeamChatScreen({required this.teamId, super.key});

  final String teamId;

  @override
  State<TeamChatScreen> createState() => _TeamChatScreenState();
}

class _TeamChatScreenState extends State<TeamChatScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  late final TeamChatCubit _chatCubit;
  final _mentionedUserIds = <String>{};
  bool _mentionTeam = false;
  Timer? _typingTimer;
  bool _loadingOlderRequest = false;

  @override
  void initState() {
    super.initState();
    _chatCubit = context.read<TeamChatCubit>();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels <= 80 && !_loadingOlderRequest) {
        _loadingOlderRequest = true;
        _chatCubit.loadOlder().whenComplete(() {
          _loadingOlderRequest = false;
        });
      }
    });
  }

  Future<void> _showMentionPicker() async {
    _mentionSheetOpen = true;
    final chatCubit = context.read<TeamChatCubit>();
    final selected = await showModalBottomSheet<Set<String>>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => BlocProvider.value(
        value: chatCubit,
        child: BlocBuilder<TeamChatCubit, TeamChatState>(
          builder: (context, state) => ListView(
            shrinkWrap: true,
            padding: EdgeInsets.only(bottom: 24.h),
            children: [
              SwitchListTile(
                title: const Text('منشن الفريق كله'),
                value: _mentionTeam,
                onChanged: (value) {
                  setState(() => _mentionTeam = value);
                  Navigator.of(sheetContext).pop(<String>{});
                },
              ),
              ...state.members.map(
                (member) => CheckboxListTile(
                  title: Text(member.playerName ?? 'عضو في الفريق'),
                  value: _mentionedUserIds.contains(member.playerId),
                  onChanged: (value) {
                    final next = {..._mentionedUserIds};
                    if (value == true) {
                      next.add(member.playerId);
                    } else {
                      next.remove(member.playerId);
                    }
                    Navigator.of(sheetContext).pop(next);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (selected != null) {
      setState(() {
        _mentionedUserIds
          ..clear()
          ..addAll(selected);
      });
      final mentionLabel = _mentionTeam
          ? 'الفريق'
          : chatCubit.state.members
                .where((member) => selected.contains(member.playerId))
                .map((member) => member.playerName)
                .firstWhere(
                  (name) => name != null && name.isNotEmpty,
                  orElse: () => 'عضو',
                );
      final current = _controller.text;
      if (current.endsWith('@')) {
        _controller
          ..text = '${current.substring(0, current.length - 1)}@$mentionLabel '
          ..selection = TextSelection.collapsed(
            offset: _controller.text.length,
          );
      }
    }
    _mentionSheetOpen = false;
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
      title: BlocBuilder<TeamChatCubit, TeamChatState>(
        buildWhen: (previous, current) => previous.teamName != current.teamName,
        builder: (context, state) => Text(
          state.teamName ?? 'محادثة الفريق',
          style: AppTextStyles.font18SemiBold,
        ),
      ),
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
            arguments: ChatSettingsArgs.team(widget.teamId),
          ),
          icon: const Icon(Icons.settings_outlined),
        ),
      ],
    ),
    body: Column(
      children: [
        Expanded(
          child: BlocBuilder<TeamChatCubit, TeamChatState>(
            builder: (context, state) {
              if (state.isLoading) {
                return const ChatLoadingSkeletonWidget();
              }
              if (state.messages.isEmpty) {
                return const ChatEmptyState(
                  title: 'ابدأوا كلامكم الأول',
                  subtitle: 'خلي التواصل بين أفراد الفريق أسهل وأسرع.',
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
                          await context.read<TeamChatCubit>().toggleReaction(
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
        SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 14.h),
            child: BlocBuilder<TeamChatCubit, TeamChatState>(
              builder: (context, state) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (state.replyTo != null)
                    ListTile(
                      dense: true,
                      title: const Text('الرد على رسالة'),
                      subtitle: Text(
                        state.replyTo!.body,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: context.read<TeamChatCubit>().clearReply,
                      ),
                    ),
                  if (state.typingUserName != null)
                    ChatTypingIndicatorWidget(
                      displayName: state.typingUserName!,
                    ),
                  ChatComposer(
                    controller: _controller,
                    onTextChanged: (value) {
                      if (value.endsWith('@') && !_mentionSheetOpen) {
                        _showMentionPicker();
                      }
                      _typingTimer?.cancel();
                      _typingTimer = Timer(
                        const Duration(milliseconds: 250),
                        () {
                          if (mounted) {
                            context.read<TeamChatCubit>().setTyping(
                              value.trim().isNotEmpty,
                            );
                          }
                        },
                      );
                    },
                    onSend: () {
                      final text = _controller.text;
                      _controller.clear();
                      _typingTimer?.cancel();
                      context.read<TeamChatCubit>().setTyping(false);
                      context.read<TeamChatCubit>().send(
                        text,
                        mentionedUserIds: _mentionedUserIds.toList(),
                        mentionedTeamIds: _mentionTeam
                            ? [widget.teamId]
                            : const [],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );

  bool _mentionSheetOpen = false;
}

class ChatEmptyState extends StatelessWidget {
  const ChatEmptyState({
    required this.title,
    required this.subtitle,
    super.key,
  });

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
              Icons.forum_outlined,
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
