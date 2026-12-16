import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import 'mal3abak_loading_widget.dart';

/// The spinner at the end of a list while more items are on the way. It asks
/// for them as soon as it is shown, so a short page that does not fill the
/// screen (and so cannot be scrolled) still continues.
class LoadMoreFooterWidget extends StatefulWidget {
  const LoadMoreFooterWidget({required this.onVisible, super.key});

  final VoidCallback onVisible;

  @override
  State<LoadMoreFooterWidget> createState() => _LoadMoreFooterWidgetState();
}

class _LoadMoreFooterWidgetState extends State<LoadMoreFooterWidget> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onVisible();
    });
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(vertical: 12.h),
    child: const Center(child: Mal3abakLoadingWidget()),
  );
}
