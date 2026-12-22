import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/animations/app_animations.dart';

/// Reveals a Home section once 20% of it enters the viewport.
class HomeScrollRevealWidget extends StatefulWidget {
  const HomeScrollRevealWidget({
    required this.controller,
    required this.child,
    super.key,
  });

  final ScrollController controller;
  final Widget child;

  @override
  State<HomeScrollRevealWidget> createState() => _HomeScrollRevealWidgetState();
}

class _HomeScrollRevealWidgetState extends State<HomeScrollRevealWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController animationController = AnimationController(
    vsync: this,
    duration: AppAnimations.slow,
    value: 1,
  );
  late final Animation<double> opacity = CurvedAnimation(
    parent: animationController,
    curve: AppAnimations.standard,
  );
  late final Animation<double> verticalOffset =
      Tween<double>(begin: 16.h, end: 0).animate(
        CurvedAnimation(
          parent: animationController,
          curve: AppAnimations.standard,
        ),
      );
  bool didReveal = false;
  bool didCheckInitialLayout = false;
  bool reduceMotion = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(checkVisibility);
    WidgetsBinding.instance.addPostFrameCallback((_) => checkVisibility());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nextReduceMotion = AppAnimations.isReduced(context);
    if (nextReduceMotion == reduceMotion) return;
    reduceMotion = nextReduceMotion;
    animationController.duration = reduceMotion
        ? AppAnimations.reducedMotionFade
        : AppAnimations.slow;
    if (didReveal && reduceMotion) animationController.value = 1;
  }

  @override
  void didUpdateWidget(HomeScrollRevealWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == widget.controller) return;
    oldWidget.controller.removeListener(checkVisibility);
    widget.controller.addListener(checkVisibility);
    WidgetsBinding.instance.addPostFrameCallback((_) => checkVisibility());
  }

  @override
  void dispose() {
    widget.controller.removeListener(checkVisibility);
    animationController.dispose();
    super.dispose();
  }

  void checkVisibility() {
    if (didReveal || !mounted) return;
    final renderObject = context.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) return;
    if (renderObject.size.height <= 0) return;
    final top = renderObject.localToGlobal(Offset.zero).dy;
    final bottom = top + renderObject.size.height;
    final screenHeight = MediaQuery.sizeOf(context).height;
    final screenPadding = MediaQuery.paddingOf(context);
    final visibleTop = screenPadding.top;
    final visibleBottom = screenHeight - screenPadding.bottom - 96.h;
    final visibleHeight =
        (bottom.clamp(visibleTop, visibleBottom) -
                top.clamp(visibleTop, visibleBottom))
            .clamp(0.0, renderObject.size.height);
    final isVisible = visibleHeight / renderObject.size.height >= 0.2;
    if (!didCheckInitialLayout) {
      didCheckInitialLayout = true;
      if (!isVisible) animationController.value = 0;
    }
    if (!isVisible) return;
    didReveal = true;
    if (didCheckInitialLayout && animationController.value == 0) {
      animationController.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animationController,
      child: RepaintBoundary(child: widget.child),
      builder: (context, child) => Opacity(
        opacity: opacity.value,
        child: Transform.translate(
          offset: Offset(0, reduceMotion ? 0 : verticalOffset.value),
          child: child,
        ),
      ),
    );
  }
}
