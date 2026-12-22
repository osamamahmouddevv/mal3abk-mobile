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
import '../../../../core/widgets/custom_skeleton_widget.dart';
import '../../data/models/pending_team_invitation_model.dart';
import '../../domain/repos/teams_repo.dart';
import 'pending_team_invitation_row_widget.dart';
import '../../../../core/styles/app_icons.dart';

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
        AppTopSnackBar.showError(context, failure.message.tr(context: context));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_loading && _items.isEmpty && _error == null) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'teams.invite.pending_title'.tr(context: context),
                style: AppTextStyles.font15Bold.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            if (!_loading && _error != null)
              IconButton(
                tooltip: 'common.retry'.tr(context: context),
                onPressed: _load,
                icon: const Icon(AppIcons.refreshRounded),
              ),
          ],
        ),
        hSpace(10),
        if (_loading)
          const CustomSkeletonWidget(height: 124, borderRadius: 18)
        else if (_error != null)
          CustomCardWidget(
            child: Text(
              _error!.tr(context: context),
              style: AppTextStyles.font12Regular.copyWith(
                color: AppColors.error,
              ),
              textAlign: TextAlign.center,
            ),
          )
        else
          CustomCardWidget(
            padding: EdgeInsets.zero,
            borderRadius: 18,
            child: AnimatedSize(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              child: Column(
                children: [
                  for (var index = 0; index < _items.length; index++)
                    TweenAnimationBuilder<double>(
                      key: ValueKey(_items[index].id),
                      tween: Tween(begin: 0, end: 1),
                      duration: const Duration(milliseconds: 280),
                      builder: (_, value, child) => Opacity(
                        opacity: value,
                        child: Transform.translate(
                          offset: Offset(0, (1 - value) * 8.h),
                          child: child,
                        ),
                      ),
                      child: PendingTeamInvitationRowWidget(
                        invitation: _items[index],
                        cancelling: _cancellingId == _items[index].id,
                        isLast: index == _items.length - 1,
                        onCancel: () => _cancel(_items[index]),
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
