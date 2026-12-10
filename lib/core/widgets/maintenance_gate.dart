import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../di/service_locator.dart';
import 'maintenance_screen.dart';

/// Blocks the whole mobile UI while the public platform status says that the
/// API is in maintenance mode. The public status endpoint remains available
/// during maintenance, so retrying can safely restore the app without a
/// restart.
class MaintenanceGate extends StatefulWidget {
  const MaintenanceGate({required this.child, super.key});

  final Widget child;

  @override
  State<MaintenanceGate> createState() => _MaintenanceGateState();
}

class _MaintenanceGateState extends State<MaintenanceGate> {
  bool _isMaintenance = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    _checkStatus();
  }

  Future<void> _checkStatus() async {
    try {
      final response = await sl<Dio>().get<Map<String, dynamic>>(
        '/api/v1/platform/status',
      );
      final data = response.data;
      final maintenance = data?['maintenance'] == true;
      final message = data?['message'];

      if (!mounted) return;
      setState(() {
        _isMaintenance = maintenance;
        _message = message is String && message.trim().isNotEmpty
            ? message.trim()
            : null;
      });
    } on DioException {
      // A status check must never prevent a user from opening the app when
      // the device is offline or the status endpoint is temporarily down.
      if (mounted) {
        setState(() {
          _isMaintenance = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isMaintenance) {
      return MaintenanceScreen(message: _message, onRetry: _checkStatus);
    }
    return widget.child;
  }
}
