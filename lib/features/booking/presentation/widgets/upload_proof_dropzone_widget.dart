import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/animations/app_animations.dart';
import '../../../../core/styles/app_colors.dart';
import 'upload_proof_empty_dropzone_widget.dart';
import 'upload_proof_ready_receipt_widget.dart';

/// Where the receipt photo is chosen. Empty it invites a photo; once a photo is chosen it turns green and shows
/// that photo with a check mark, so it is obvious the receipt is attached and ready.
class UploadProofDropzoneWidget extends StatelessWidget {
  const UploadProofDropzoneWidget({
    required this.fileBytes,
    required this.onTap,
    super.key,
  });

  final Uint8List? fileBytes;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16.r);
    final bytes = fileBytes;
    final hasFile = bytes != null;

    return AnimatedContainer(
      duration: AppAnimations.duration(context, AppAnimations.base),
      curve: AppAnimations.standard,
      decoration: BoxDecoration(
        color: hasFile ? AppColors.successLight : AppColors.white,
        borderRadius: radius,
        border: hasFile
            ? Border.all(color: AppColors.successGreen, width: 2)
            : null,
      ),
      child: CustomPaint(
        foregroundPainter: hasFile
            ? null
            : _DashedRoundedBorderPainter(
                color: AppColors.checkboxBorder,
                radius: radius,
              ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: AnimatedSize(
              duration: AppAnimations.duration(context, AppAnimations.slow),
              curve: AppAnimations.standard,
              alignment: Alignment.topCenter,
              child: AnimatedSwitcher(
                duration: AppAnimations.duration(context, AppAnimations.slow),
                switchInCurve: AppAnimations.standard,
                switchOutCurve: AppAnimations.exit,
                child: hasFile
                    ? UploadProofReadyReceiptWidget(
                        key: const ValueKey('ready'),
                        bytes: bytes,
                      )
                    : const UploadProofEmptyDropzoneWidget(
                        key: ValueKey('empty'),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedRoundedBorderPainter extends CustomPainter {
  const _DashedRoundedBorderPainter({
    required this.color,
    required this.radius,
  });

  final Color color;
  final BorderRadius radius;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 2.0;
    const dashLength = 8.0;
    const gapLength = 5.0;
    final rect = Offset.zero & size;
    final rrect = radius.toRRect(rect).deflate(strokeWidth / 2);
    final path = Path()..addRRect(rrect);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = (distance + dashLength).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance = end + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedRoundedBorderPainter oldDelegate) =>
      color != oldDelegate.color || radius != oldDelegate.radius;
}
