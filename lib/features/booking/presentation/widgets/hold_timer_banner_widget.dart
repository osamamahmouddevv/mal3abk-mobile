import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/widgets/hold_countdown_builder.dart';
import 'deposit_timer_banner_widget.dart';

/// The deposit deadline counting down from the server's hold expiry.
class HoldTimerBannerWidget extends StatelessWidget {
  const HoldTimerBannerWidget({
    required this.expiresAtUtc,
    required this.totalDuration,
    super.key,
    this.onExpired,
  });

  final DateTime expiresAtUtc;
  final Duration totalDuration;
  final VoidCallback? onExpired;

  @override
  Widget build(BuildContext context) {
    return HoldCountdownBuilder(
      expiresAtUtc: expiresAtUtc,
      onExpired: onExpired,
      builder: (context, remaining) {
        final totalSeconds = totalDuration.inSeconds;
        final progress = totalSeconds <= 0
            ? 0.0
            : (remaining.inSeconds / totalSeconds).clamp(0.0, 1.0);
        return DepositTimerBannerWidget(
          remaining: HoldCountdownBuilder.format(
            remaining,
            context.locale.languageCode,
          ),
          progress: progress,
          isExpired: remaining == Duration.zero,
          isCritical:
              remaining > Duration.zero &&
              remaining <= const Duration(minutes: 5),
        );
      },
    );
  }
}
