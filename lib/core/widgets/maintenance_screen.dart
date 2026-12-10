import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../styles/app_colors.dart';
import 'custom_state_widget.dart';

class MaintenanceScreen extends StatelessWidget {
  const MaintenanceScreen({required this.onRetry, super.key, this.message});

  final String? message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      body: SafeArea(
        child: CustomStateWidget(
          icon: const Icon(Icons.construction_rounded, size: 48),
          title: 'maintenance.title'.tr(context: context),
          description:
              message ?? 'maintenance.description'.tr(context: context),
          actionText: 'common.retry'.tr(context: context),
          onActionTap: onRetry,
        ),
      ),
    );
  }
}
