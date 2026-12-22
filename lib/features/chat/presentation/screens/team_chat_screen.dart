// The chat screen intentionally keeps its responsive values at runtime.
// ignore_for_file: prefer_const_constructors

import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/routes/routes.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/custom_app_bar_widget.dart';
import '../../../../core/widgets/app_top_snack_bar.dart';
import '../../data/models/chat_message_model.dart';
import '../cubit/team_chat_cubit.dart';
import '../widgets/chat_composer.dart';
import '../widgets/chat_message_actions_sheet.dart';
import '../widgets/chat_message_readers_sheet.dart';
import '../widgets/chat_message_list.dart';
import '../widgets/chat_scope_tabs_widget.dart';
import '../widgets/chat_settings_sheet_widget.dart';
import 'chat_settings_args.dart';
import '../../../../core/styles/app_icons.dart';

class TeamDirectChatArgs {
  const TeamDirectChatArgs({required this.teamId, required this.otherTeamId});

  final String teamId;
  final String otherTeamId;
}

class TeamChatScreen extends StatefulWidget {
  const TeamChatScreen({required this.teamId, this.otherTeamId, super.key});

  final String teamId;
  final String? otherTeamId;

  bool get isDirect => otherTeamId != null;

  @override
  State<TeamChatScreen> createState() => _TeamChatScreenState();
}

class _TeamChatScreenState extends State<TeamChatScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  late final TeamChatCubit _chatCubit;
  final _mentionedUserIds = <String>{};
  bool _mentionTeam = false;
  bool _mentionSheetOpen = false;
  bool _loadingOlderRequest = false;
  Timer? _typingTimer;

  @override
  void initState() {
    super.initState();
    _chatCubit = context.read<TeamChatCubit>();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.hasClients &&
        _scrollController.position.maxScrollExtent > 0 &&
        _scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 80 &&
        !_loadingOlderRequest) {
      final previousOffset = _scrollController.offset;
      final previousMaxScrollExtent =
          _scrollController.position.maxScrollExtent;
      _loadingOlderRequest = true;
      _chatCubit.loadOlder().whenComplete(() {
        _loadingOlderRequest = false;
        if (!mounted || !_scrollController.hasClients) return;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || !_scrollController.hasClients) return;
          final addedExtent =
              _scrollController.position.maxScrollExtent -
              previousMaxScrollExtent;
          if (addedExtent <= 0) return;
          final targetOffset = (previousOffset + addedExtent).clamp(
            0.0,
            _scrollController.position.maxScrollExtent,
          );
          _scrollController.jumpTo(targetOffset);
        });
      });
    }
  }

  Future<void> _showMentionPicker() async {
    _mentionSheetOpen = true;
    final selected = await showModalBottomSheet<Set<String>>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => BlocProvider.value(
        value: _chatCubit,
        child: BlocBuilder<TeamChatCubit, TeamChatState>(
          builder: (context, state) => ListView(
            shrinkWrap: true,
            padding: EdgeInsets.only(bottom: 24.h),
            children: [
              SwitchListTile(
                title: Text('chat.mention_everyone'.tr()),
                value: _mentionTeam,
                onChanged: (value) {
                  setState(() => _mentionTeam = value);
                  Navigator.of(sheetContext).pop(<String>{});
                },
              ),
              ...state.members.map(
                (member) => CheckboxListTile(
                  title: Text(
                    member.playerName ?? 'chat.team_member_fallback'.tr(),
                  ),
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
    if (!mounted) return;
    _mentionSheetOpen = false;
    if (selected == null) return;
    setState(() {
      _mentionedUserIds
        ..clear()
        ..addAll(selected);
    });
    final mentionLabel = _mentionTeam
        ? 'chat.team_fallback'.tr()
        : _chatCubit.state.members
              .where((member) => selected.contains(member.playerId))
              .map((member) => member.playerName)
              .firstWhere(
                (name) => name != null && name.isNotEmpty,
                orElse: () => 'chat.member_fallback'.tr(),
              );
    final current = _controller.text;
    if (current.endsWith('@')) {
      _controller
        ..text = '${current.substring(0, current.length - 1)}@$mentionLabel '
        ..selection = TextSelection.collapsed(offset: _controller.text.length);
    }
  }

  Future<void> _handleAction(
    ({ChatMessageModel message, ChatMessageAction action}) value,
  ) async {
    final action = value.action;
    switch (action.type) {
      case ChatMessageActionType.reaction:
        if (action.reaction != null) {
          await _chatCubit.toggleReaction(value.message, action.reaction!);
        }
      case ChatMessageActionType.reply:
        _chatCubit.replyTo(value.message);
      case ChatMessageActionType.seenBy:
        await ChatMessageReadersSheet.show(
          context,
          api: _chatCubit.api,
          message: value.message,
        );
      case ChatMessageActionType.report:
        final sent = await _chatCubit.reportMessage(value.message);
        if (!mounted) return;
        if (sent) {
          AppTopSnackBar.showSuccess(context, 'chat.report_sent'.tr());
        } else {
          AppTopSnackBar.showError(context, 'chat.report_failed'.tr());
        }
    }
  }

  @override
  void dispose() {
    _typingTimer?.cancel();
    _chatCubit.setTyping(false);
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.pageBackground,
    appBar: CustomAppBarWidget(
      title: _chatTitle,
      subtitle: widget.isDirect
          ? 'chat.direct_subtitle'.tr()
          : 'chat.team_subtitle'.tr(),
      actions: [
        if (!widget.isDirect)
          _ChatSettingsButton(
            onPressed: () => ChatSettingsSheetWidget.show(
              context: context,
              args: ChatSettingsArgs.team(widget.teamId),
            ),
          ),
      ],
    ),
    body: Column(
      children: [
        if (!widget.isDirect)
          ChatScopeTabsWidget(
            isTeamSelected: true,
            onTeamTap: () {},
            onGlobalTap: () => Navigator.pushReplacementNamed(
              context,
              AppRoutes.globalChat,
              arguments: widget.teamId,
            ),
          ),
        Expanded(
          child: BlocBuilder<TeamChatCubit, TeamChatState>(
            builder: (context, state) => ChatMessageList(
              messages: state.messages,
              isLoading: state.isLoading,
              isLoadingMore: state.isLoadingMore,
              error: state.error,
              scrollController: _scrollController,
              locale: context.locale.languageCode,
              emptyTitle: 'chat.team_empty_title'.tr(),
              emptySubtitle: 'chat.team_empty_subtitle'.tr(),
              onRetry: () => widget.isDirect
                  ? _chatCubit.loadDirect(widget.teamId, widget.otherTeamId!)
                  : _chatCubit.load(widget.teamId),
              onAction: _handleAction,
            ),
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
                    _ReplyComposerBanner(
                      message: state.replyTo!,
                      onClose: _chatCubit.clearReply,
                    ),
                  if (state.typingUserName != null)
                    _TypingLine(name: state.typingUserName!),
                  ChatComposer(
                    controller: _controller,
                    isSending: state.isSending,
                    onTextChanged: (value) {
                      if (!widget.isDirect &&
                          value.endsWith('@') &&
                          !_mentionSheetOpen) {
                        _showMentionPicker();
                      }
                      _typingTimer?.cancel();
                      _typingTimer = Timer(
                        const Duration(milliseconds: 250),
                        () => mounted
                            ? _chatCubit.setTyping(value.trim().isNotEmpty)
                            : null,
                      );
                    },
                    onSend: () {
                      final text = _controller.text;
                      _controller.clear();
                      _typingTimer?.cancel();
                      _chatCubit.setTyping(false);
                      _chatCubit.send(
                        text,
                        mentionedUserIds: widget.isDirect
                            ? const []
                            : _mentionedUserIds.toList(),
                        mentionedTeamIds: !widget.isDirect && _mentionTeam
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

  String get _chatTitle =>
      _chatCubit.state.teamName ??
      (widget.isDirect ? 'chat.direct_title'.tr() : 'chat.team_title'.tr());
}

class _ChatSettingsButton extends StatelessWidget {
  const _ChatSettingsButton({required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onPressed,
    tooltip: 'chat.settings_title'.tr(),
    style: IconButton.styleFrom(
      backgroundColor: AppColors.white,
      foregroundColor: AppColors.brandNavy,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
    ),
    icon: const Icon(AppIcons.settingsOutlined),
  );
}

class _ReplyComposerBanner extends StatelessWidget {
  const _ReplyComposerBanner({required this.message, required this.onClose});
  final ChatMessageModel message;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: EdgeInsets.only(bottom: 7.h),
    padding: EdgeInsetsDirectional.only(
      start: 12.w,
      end: 5.w,
      top: 6.h,
      bottom: 6.h,
    ),
    decoration: BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(13.r),
      border: BorderDirectional(
        start: BorderSide(color: AppColors.brandRed, width: 3.w),
      ),
    ),
    child: Row(
      children: [
        const Icon(AppIcons.replyRounded, color: AppColors.brandNavy, size: 18),
        SizedBox(width: 7.w),
        Expanded(
          child: Text(
            'chat.reply_preview'.tr(
              namedArgs: {
                'name': message.senderName ?? 'chat.message_fallback'.tr(),
                'message': message.body,
              },
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.font12Regular,
          ),
        ),
        IconButton(
          onPressed: onClose,
          icon: const Icon(AppIcons.close, size: 18),
        ),
      ],
    ),
  );
}

class _TypingLine extends StatelessWidget {
  const _TypingLine({required this.name});
  final String name;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerEnd,
    child: Padding(
      padding: EdgeInsetsDirectional.only(bottom: 5.h, end: 8.w),
      child: Text(
        'chat.typing'.tr(namedArgs: {'name': name}),
        style: AppTextStyles.font12Regular.copyWith(color: AppColors.brandNavy),
      ),
    ),
  );
}
