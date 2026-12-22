import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';

class HomeNearbyPitchPageIndicatorWidget extends StatelessWidget {
  const HomeNearbyPitchPageIndicatorWidget({
    required this.controller,
    required this.currentPage,
    required this.count,
    required this.reduceMotion,
    super.key,
  });

  final PageController controller;
  final int currentPage;
  final int count;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final page = controller.hasClients
            ? controller.page ?? currentPage.toDouble()
            : currentPage.toDouble();
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var index = 0; index < count; index++) ...[
              if (index > 0) vSpace(5),
              AnimatedContainer(
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 100),
                width: reduceMotion
                    ? (index == currentPage ? 16 : 6).w
                    : (6 + (12 * (1 - (page - index).abs()).clamp(0, 1))).w,
                height: 6.r,
                decoration: BoxDecoration(
                  color: index == currentPage
                      ? AppColors.brandNavy
                      : AppColors.borderInput,
                  borderRadius: BorderRadius.circular(3.r),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
