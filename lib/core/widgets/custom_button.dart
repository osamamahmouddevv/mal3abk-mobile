import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../app/app_spaces.dart';
import 'fade_slide_in_widget.dart';
import '../styles/app_colors.dart';
import '../styles/app_motion.dart';
import '../styles/app_text_styles.dart';
import 'press_scale_widget.dart';
import 'mal3abak_loading_widget.dart';

enum CustomButtonType { primary, secondary, outline, ghost }

class CustomButton extends StatelessWidget {
  const CustomButton({
    required this.text,
    required this.onTap,
    super.key,
    this.type = CustomButtonType.primary,
    this.isLoading = false,
    this.enabled = true,
    this.height,
    this.width,
    this.borderRadius,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.textStyle,
    this.padding,
    this.icon,
    this.boxShadow,
    this.loadingBallColor,
    this.loadingPatternColor,
    this.animateIn = true,
    this.dashedBorder = false,
  });

  final String text;
  final VoidCallback onTap;
  final CustomButtonType type;
  final bool isLoading;
  final bool enabled;
  final double? height;
  final double? width;
  final double? borderRadius;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;
  final TextStyle? textStyle;
  final EdgeInsetsGeometry? padding;
  final Widget? icon;
  final List<BoxShadow>? boxShadow;
  final Color? loadingBallColor;
  final Color? loadingPatternColor;
  final bool animateIn;
  final bool dashedBorder;

  @override
  Widget build(BuildContext context) {
    final effectiveRadius = BorderRadius.circular((borderRadius ?? 14).r);

    Color bg;
    Color fg;
    Border? border;

    switch (type) {
      case CustomButtonType.primary:
        bg = backgroundColor ?? AppColors.brandRed;
        fg = foregroundColor ?? AppColors.white;
        break;
      case CustomButtonType.secondary:
        bg = backgroundColor ?? AppColors.brandNavy;
        fg = foregroundColor ?? AppColors.white;
        break;
      case CustomButtonType.outline:
        bg = backgroundColor ?? Colors.transparent;
        fg = foregroundColor ?? AppColors.brandNavy;
        if (!dashedBorder) {
          border = Border.all(
            color: borderColor ?? AppColors.borderInput,
            width: 1.2,
          );
        }
        break;
      case CustomButtonType.ghost:
        bg = backgroundColor ?? Colors.transparent;
        fg = foregroundColor ?? AppColors.textSecondary;
        break;
    }

    if (!enabled) {
      bg = bg.withValues(alpha: 0.5);
      fg = fg.withValues(alpha: 0.6);
    }

    final button = PressScaleWidget(
      enabled: enabled && !isLoading,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: (enabled && !isLoading) ? onTap : null,
          borderRadius: effectiveRadius,
          child: CustomPaint(
            painter: dashedBorder
                ? _DashedButtonBorderPainter(
                    color: borderColor ?? AppColors.borderInput,
                    borderRadius: effectiveRadius,
                  )
                : null,
            child: Container(
              width: width,
              padding: padding ?? EdgeInsets.symmetric(horizontal: 16.w),
              height: height ?? 52.h,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: effectiveRadius,
                border: border,
                boxShadow: boxShadow,
              ),
              child: AnimatedSwitcher(
                duration: AppMotion.fast,
                child: isLoading
                    ? RSizedBox(
                        key: const ValueKey('loading'),
                        width: 24.w,
                        height: 24.h,
                        child: const Mal3abakLoadingWidget(),
                      )
                    : Row(
                        key: const ValueKey('content'),
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (icon != null) ...[icon!, vSpace(8)],
                          // Shrinks a long label to fit instead of overflowing.
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                text,
                                maxLines: 1,
                                style:
                                    textStyle ??
                                    AppTextStyles.font16SemiBold.copyWith(
                                      color: fg,
                                    ),
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );

    return animateIn ? FadeSlideInWidget(child: button) : button;
  }
}

class _DashedButtonBorderPainter extends CustomPainter {
  const _DashedButtonBorderPainter({
    required this.color,
    required this.borderRadius,
  });

  final Color color;
  final BorderRadius borderRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final path = Path()..addRRect(borderRadius.toRRect(rect).deflate(0.7));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = (distance + 6).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance = end + 4;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedButtonBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.borderRadius != borderRadius;
}
