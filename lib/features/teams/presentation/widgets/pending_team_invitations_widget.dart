import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/utils/media_url.dart';
import '../../../../core/widgets/custom_card_widget.dart';
import '../../../../core/widgets/custom_skeleton_widget.dart';
import '../../data/models/pending_team_invitation_model.dart';
import '../../domain/repos/teams_repo.dart';

class PendingTeamInvitationsWidget extends StatefulWidget {
  const PendingTeamInvitationsWidget({required this.teamId, super.key});

  final String teamId;

  @override
  State<PendingTeamInvitationsWidget> createState() =>
      _PendingTeamInvitationsWidgetState();
}

class _PendingTeamInvitationsWidgetState
    extends State<PendingTeamInvitationsWidget> {
  List<PendingTeamInvitationModel> _items = const [];
  bool _loading = true;
  String? _error;
  String? _cancellingId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final result = await sl<TeamsRepo>().getPendingInvitations(widget.teamId);
    if (!mounted) return;
    result.when(
      success: (items) => setState(() {
        _items = items;
        _loading = false;
      }),
      failure: (failure) => setState(() {
        _error = failure.message;
        _loading = false;
      }),
    );
  }

  Future<void> _cancel(PendingTeamInvitationModel invitation) async {
    if (_cancellingId != null) return;
    setState(() => _cancellingId = invitation.id);
    final result = await sl<TeamsRepo>().cancelInvitation(
      widget.teamId,
      invitation.id,
    );
    if (!mounted) return;
    result.when(
      success: (_) => setState(() {
        _items = _items.where((item) => item.id != invitation.id).toList();
        _cancellingId = null;
      }),
      failure: (failure) {
        setState(() => _cancellingId = null);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failure.message.tr(context: context))),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_loading && _items.isEmpty && _error == null) {
      return const SizedBox.shrink();
    }
    return CustomCardWidget(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.schedule_send_rounded,
                color: AppColors.brandNavy,
                size: 22.r,
              ),
              hSpace(8),
              Expanded(
                child: Text(
                  'teams.invite.pending_title'.tr(context: context),
                  style: AppTextStyles.font15Bold,
                ),
              ),
              if (!_loading)
                IconButton(
                  tooltip: 'common.retry'.tr(context: context),
                  onPressed: _load,
                  icon: const Icon(Icons.refresh_rounded),
                ),
            ],
          ),
          if (_loading)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: CustomSkeletonWidget(height: 72, borderRadius: 14),
            )
          else if (_error != null)
            Padding(
              padding: EdgeInsets.only(top: 8.h),
              child: Text(
                _error!.tr(context: context),
                style: AppTextStyles.font12Regular.copyWith(
                  color: AppColors.error,
                ),
                textAlign: TextAlign.center,
              ),
            )
          else
            AnimatedSize(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              child: Column(
                children: [
                  for (final invitation in _items)
                    TweenAnimationBuilder<double>(
                      key: ValueKey(invitation.id),
                      tween: Tween(begin: 0, end: 1),
                      duration: const Duration(milliseconds: 280),
                      builder: (_, value, child) => Opacity(
                        opacity: value,
                        child: Transform.translate(
                          offset: Offset(0, (1 - value) * 8.h),
                          child: child,
                        ),
                      ),
                      child: _InvitationRow(
                        invitation: invitation,
                        cancelling: _cancellingId == invitation.id,
                        onCancel: () => _cancel(invitation),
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

class _InvitationRow extends StatelessWidget {
  const _InvitationRow({
    required this.invitation,
    required this.cancelling,
    required this.onCancel,
  });

  final PendingTeamInvitationModel invitation;
  final bool cancelling;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final name =
        invitation.invitedPlayerName ??
        'teams.invite.pending_player'.tr(context: context);
    final avatarUrl = MediaUrl.resolve(invitation.invitedPlayerAvatarUrl);
    return Padding(
      padding: EdgeInsets.only(top: 10.h),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20.r,
            backgroundColor: AppColors.brandNavy,
            backgroundImage: avatarUrl == null ? null : NetworkImage(avatarUrl),
            child: avatarUrl == null
                ? Text(
                    name.characters.first,
                    style: AppTextStyles.font13Bold.copyWith(
                      color: AppColors.white,
                    ),
                  )
                : null,
          ),
          hSpace(10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: AppTextStyles.font13SemiBold),
                hSpace(2),
                Text(
                  'teams.invite.pending_until'.tr(
                    context: context,
                    namedArgs: {
                      'date': DateFormat.yMd().format(
                        invitation.expiresAtUtc.toLocal(),
                      ),
                    },
                  ),
                  style: AppTextStyles.font11Regular.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: cancelling ? null : onCancel,
            child: Text(
              cancelling
                  ? 'common.sending'.tr(context: context)
                  : 'teams.invite.cancel'.tr(context: context),
              style: AppTextStyles.font12SemiBold.copyWith(
                color: AppColors.error,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
