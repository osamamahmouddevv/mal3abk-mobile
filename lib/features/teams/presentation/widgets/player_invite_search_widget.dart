import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/app_top_snack_bar.dart';
import '../../../../core/widgets/custom_card_widget.dart';
import '../../../../core/widgets/mal3abak_loading_widget.dart';
import '../../../profile/data/models/player_search_result_model.dart';
import '../../../profile/domain/repos/profile_repo.dart';
import '../../domain/repos/teams_repo.dart';
import 'player_invite_row_widget.dart';
import '../../../../core/styles/app_icons.dart';

class PlayerInviteSearchWidget extends StatefulWidget {
  const PlayerInviteSearchWidget({
    required this.teamId,
    this.onInvitationSent,
    super.key,
  });

  final String teamId;
  final VoidCallback? onInvitationSent;

  @override
  State<PlayerInviteSearchWidget> createState() =>
      _PlayerInviteSearchWidgetState();
}

class _PlayerInviteSearchWidgetState extends State<PlayerInviteSearchWidget> {
  final _controller = TextEditingController();
  Timer? _debounce;
  List<PlayerSearchResultModel> _players = const [];
  bool _loading = false;
  String? _sendingPlayerId;
  final Set<String> _invitedPlayerIds = <String>{};

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _search(String value) {
    _debounce?.cancel();
    final query = value.trim();
    if (query.length < 2) {
      setState(() {
        _players = const [];
        _loading = false;
      });
      return;
    }

    setState(() => _loading = true);
    _debounce = Timer(const Duration(milliseconds: 320), () async {
      final result = await sl<ProfileRepo>().searchPlayers(query);
      if (!mounted) return;
      result.when(
        success: (players) => setState(() {
          _players = players;
          _loading = false;
        }),
        failure: (_) => setState(() {
          _players = const [];
          _loading = false;
        }),
      );
    });
  }

  Future<void> _invite(PlayerSearchResultModel player) async {
    if (_sendingPlayerId != null) return;
    setState(() => _sendingPlayerId = player.id);
    final result = await sl<TeamsRepo>().createInvitation(
      widget.teamId,
      invitedPlayerId: player.id,
    );
    if (!mounted) return;
    setState(() => _sendingPlayerId = null);
    result.when(
      success: (_) {
        setState(() => _invitedPlayerIds.add(player.id));
        widget.onInvitationSent?.call();
        AppTopSnackBar.showSuccess(
          context,
          'teams.invite.player_sent'.tr(context: context),
        );
      },
      failure: (failure) => AppTopSnackBar.showError(
        context,
        failure.message.tr(context: context),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasQuery = _controller.text.trim().length >= 2;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'teams.invite.search_title'.tr(context: context),
          style: AppTextStyles.font16Bold,
        ),
        hSpace(10),
        TextField(
          controller: _controller,
          onChanged: _search,
          onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'teams.invite.search_hint'.tr(context: context),
            prefixIcon: Icon(
              AppIcons.searchRounded,
              color: AppColors.textSecondary,
              size: 22.r,
            ),
            suffixIcon: _controller.text.isEmpty
                ? null
                : IconButton(
                    onPressed: () {
                      _controller.clear();
                      _search('');
                    },
                    icon: const Icon(AppIcons.closeRounded),
                  ),
            isDense: true,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 14.w,
              vertical: 12.h,
            ),
            filled: true,
            fillColor: AppColors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: const BorderSide(color: AppColors.borderInput),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: const BorderSide(color: AppColors.borderInput),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: const BorderSide(
                color: AppColors.brandNavy,
                width: 1.5,
              ),
            ),
            hintStyle: AppTextStyles.font14Regular.copyWith(
              color: AppColors.textMuted,
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.only(top: 10.h),
          child: AnimatedSize(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            child: !hasQuery
                ? const SizedBox.shrink()
                : _loading
                ? Padding(
                    padding: EdgeInsets.only(top: 16.h),
                    child: const Center(child: Mal3abakLoadingWidget()),
                  )
                : _players.isEmpty
                ? Padding(
                    padding: EdgeInsets.only(top: 16.h),
                    child: Text(
                      'teams.invite.search_empty'.tr(context: context),
                      style: AppTextStyles.font12Regular,
                      textAlign: TextAlign.center,
                    ),
                  )
                : CustomCardWidget(
                    padding: EdgeInsets.zero,
                    borderRadius: 18,
                    child: Column(
                      children: [
                        for (var index = 0; index < _players.length; index++)
                          TweenAnimationBuilder<double>(
                            key: ValueKey(_players[index].id),
                            tween: Tween(begin: 0, end: 1),
                            duration: const Duration(milliseconds: 260),
                            builder: (_, value, child) => Opacity(
                              opacity: value,
                              child: Transform.translate(
                                offset: Offset(0, (1 - value) * 8.h),
                                child: child,
                              ),
                            ),
                            child: PlayerInviteRowWidget(
                              player: _players[index],
                              sent: _invitedPlayerIds.contains(
                                _players[index].id,
                              ),
                              sending: _sendingPlayerId == _players[index].id,
                              isLast: index == _players.length - 1,
                              onInvite: () => _invite(_players[index]),
                            ),
                          ),
                      ],
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}
