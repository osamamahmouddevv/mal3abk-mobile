import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../app/app_spaces.dart';
import '../offline/network_status.dart';
import '../styles/app_colors.dart';
import '../styles/app_icons.dart';
import '../styles/app_text_styles.dart';
import '../theme/app_system_ui.dart';
import '../utils/relative_time.dart';

/// Puts a bar above every screen while the app cannot reach the API, saying
/// how old the data on screen is.
///
/// The tree around [child] keeps the same shape whether the bar shows or not,
/// so the navigator under it never loses its state.
class OfflineBannerWidget extends StatelessWidget {
  const OfflineBannerWidget({
    required this.status,
    required this.child,
    super.key,
  });

  final ValueListenable<NetworkStatusState> status;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<NetworkStatusState>(
      valueListenable: status,
      child: child,
      builder: (context, state, child) {
        final media = MediaQuery.of(context);
        return Column(
          children: [
            _OfflineBar(state: state),
            Expanded(
              child: MediaQuery(
                data: state.isOffline
                    ? media.removePadding(removeTop: true)
                    : media,
                child: child!,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _OfflineBar extends StatelessWidget {
  const _OfflineBar({required this.state});

  final NetworkStatusState state;

  @override
  Widget build(BuildContext context) {
    if (!state.isOffline) return const SizedBox.shrink();
    final since = state.showingCachedSince;
    final message = since == null
        ? 'offline.no_connection'.tr(context: context)
        : 'offline.showing_saved'.tr(
            context: context,
            args: [RelativeTime.since(since, context.locale.languageCode)],
          );
    return AnnotatedRegion(
      value: AppSystemUi.onDark,
      child: Material(
        color: AppColors.offlineBanner,
        child: SafeArea(
          bottom: false,
          child: Semantics(
            liveRegion: true,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: Row(
                children: [
                  Icon(
                    AppIcons.wifiOffRounded,
                    size: 18.r,
                    color: AppColors.white,
                  ),
                  vSpace(9),
                  Expanded(
                    child: Text(
                      message,
                      style: AppTextStyles.font12Medium.copyWith(
                        color: AppColors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
