import 'dart:io';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/widgets/app_state_screen.dart';

class ForceUpdateScreen extends StatelessWidget {
  const ForceUpdateScreen({super.key, this.storeUrlOverride});

  final String? storeUrlOverride;

  static const String _playStoreUrl =
      'https://play.google.com/store/apps/details?id=com.malabak.app';
  static const String _appStoreUrl = 'https://apps.apple.com/app/id6470000000';

  Future<void> _openStore() async {
    final urlString =
        storeUrlOverride ?? (Platform.isIOS ? _appStoreUrl : _playStoreUrl);
    final uri = Uri.parse(urlString);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) => AppStateScreen(
    mode: AppStateScreenMode.forceUpdate,
    onAction: _openStore,
  );
}
