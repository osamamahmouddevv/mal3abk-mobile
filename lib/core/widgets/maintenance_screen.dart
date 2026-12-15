import 'package:flutter/material.dart';

import 'app_state_screen.dart';

class MaintenanceScreen extends StatelessWidget {
  const MaintenanceScreen({required this.onRetry, super.key, this.message});

  final String? message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => AppStateScreen(
    mode: AppStateScreenMode.maintenance,
    message: message,
    onAction: onRetry,
  );
}
