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
import '../../../profile/data/models/player_search_result_model.dart';
import '../../../profile/domain/repos/profile_repo.dart';
import '../../domain/repos/teams_repo.dart';

class PlayerInviteSearchWidget extends StatefulWidget {
  const PlayerInviteSearchWidget({required this.teamId, super.key});

  final String teamId;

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
      success: (_) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('teams.invite.player_sent'.tr(context: context))),
      ),
      failure: (failure) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(failure.message.tr(context: context))),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasQuery = _controller.text.trim().length >= 2;
    return CustomCardWidget(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.person_search_rounded, color: AppColors.brandNavy, size: 22.r),
              hSpace(8),
              Expanded(
                child: Text(
                  'teams.invite.search_title'.tr(context: context),
                  style: AppTextStyles.font15Bold,
                ),
              ),
            ],
          ),
          hSpace(5),
          Text(
            'teams.invite.search_subtitle'.tr(context: context),
            style: AppTextStyles.font12Regular,
          ),
          hSpace(12),
          TextField(
            controller: _controller,
            onChanged: _search,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'teams.invite.search_hint'.tr(context: context),
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _controller.text.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () {
                        _controller.clear();
                        _search('');
                      },
                      icon: const Icon(Icons.close_rounded),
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
                        : Column(
                            children: [
                              for (final player in _players)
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
                                  child: ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    leading: CircleAvatar(
                                      backgroundColor: AppColors.brandNavy,
                                      backgroundImage: player.avatarUrl == null
                                          ? null
                                          : NetworkImage(player.avatarUrl!),
                                      child: player.avatarUrl == null
                                          ? Text(
                                              player.fullName.characters.first,
                                              style: AppTextStyles.font13Bold.copyWith(color: AppColors.white),
                                            )
                                          : null,
                                    ),
                                    title: Text(player.fullName, style: AppTextStyles.font13SemiBold),
                                    subtitle: player.city == null ? null : Text(player.city!, style: AppTextStyles.font11Regular),
                                    trailing: FilledButton.tonal(
                                      onPressed: _sendingPlayerId == null ? () => _invite(player) : null,
                                      child: Text(
                                        _sendingPlayerId == player.id
                                            ? 'common.sending'.tr(context: context)
                                            : 'teams.invite.send'.tr(context: context),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
          ),
        ],
      ),
    );
  }
}
