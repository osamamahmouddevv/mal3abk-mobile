import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/custom_card_widget.dart';
import '../../../../core/widgets/initials_avatar_widget.dart';
import '../../../profile/data/models/player_search_result_model.dart';
import '../../../profile/domain/repos/profile_repo.dart';
import '../../domain/repos/teams_repo.dart';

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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('teams.invite.player_sent'.tr(context: context)),
          ),
        );
      },
      failure: (failure) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(failure.message.tr(context: context))),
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
              Icons.search_rounded,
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
                    icon: const Icon(Icons.close_rounded),
                  ),
            filled: false,
            isDense: true,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 4.w,
              vertical: 10.h,
            ),
            border: const UnderlineInputBorder(
              borderSide: BorderSide(color: AppColors.brandNavy, width: 1.4),
            ),
            enabledBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: AppColors.brandNavy, width: 1.4),
            ),
            focusedBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: AppColors.brandNavy, width: 1.8),
            ),
            hintStyle: AppTextStyles.font14Regular.copyWith(
              color: AppColors.textMuted,
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          child: !hasQuery
              ? const SizedBox.shrink()
              : _loading
              ? Padding(
                  padding: EdgeInsets.only(top: 16.h),
                  child: const Center(child: CircularProgressIndicator()),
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
                      for (final (index, player) in _players.indexed)
                        TweenAnimationBuilder<double>(
                          key: ValueKey(player.id),
                          tween: Tween(begin: 0, end: 1),
                          duration: const Duration(milliseconds: 260),
                          builder: (_, value, child) => Opacity(
                            opacity: value,
                            child: Transform.translate(
                              offset: Offset(0, (1 - value) * 8.h),
                              child: child,
                            ),
                          ),
                          child: Column(
                            children: [
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 12.w,
                                  vertical: 10.h,
                                ),
                                child: Row(
                                  children: [
                                    if (player.avatarUrl != null)
                                      CircleAvatar(
                                        radius: 20.r,
                                        backgroundImage: NetworkImage(
                                          player.avatarUrl!,
                                        ),
                                      )
                                    else
                                      InitialsAvatarWidget(
                                        initials:
                                            player.fullName.characters.first,
                                        color: AppColors.lightSurfaceDeep,
                                        size: 40,
                                        textStyle: AppTextStyles.font13Bold
                                            .copyWith(
                                              color: AppColors.brandNavy,
                                            ),
                                      ),
                                    hSpace(10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            player.fullName,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTextStyles.font14SemiBold,
                                          ),
                                          if (player.city != null) ...[
                                            hSpace(2),
                                            Text(
                                              player.city!,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style:
                                                  AppTextStyles.font11Regular,
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    FilledButton.tonal(
                                      onPressed:
                                          _sendingPlayerId == null &&
                                              !_invitedPlayerIds.contains(
                                                player.id,
                                              )
                                          ? () => _invite(player)
                                          : null,
                                      style: FilledButton.styleFrom(
                                        backgroundColor:
                                            _invitedPlayerIds.contains(
                                                  player.id,
                                                ) ||
                                                _sendingPlayerId == player.id
                                            ? AppColors.successLight
                                            : AppColors.redLight,
                                        foregroundColor:
                                            _invitedPlayerIds.contains(
                                                  player.id,
                                                ) ||
                                                _sendingPlayerId == player.id
                                            ? AppColors.successText
                                            : AppColors.brandRed,
                                        minimumSize: Size(68.w, 38.h),
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 10.w,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            10.r,
                                          ),
                                        ),
                                      ),
                                      child: Text(
                                        _invitedPlayerIds.contains(player.id) ||
                                                _sendingPlayerId == player.id
                                            ? 'teams.invite.sent'.tr(
                                                context: context,
                                              )
                                            : 'teams.invite.send'.tr(
                                                context: context,
                                              ),
                                        style: AppTextStyles.font12SemiBold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (index < _players.length - 1)
                                const Divider(height: 1),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}
