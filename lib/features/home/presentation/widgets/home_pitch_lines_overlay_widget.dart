import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/styles/app_colors.dart';

/// A quiet pitch-line motif that drifts more slowly than the venue photo.
class HomePitchLinesOverlayWidget extends StatelessWidget {
  const HomePitchLinesOverlayWidget({
    required this.scrollController,
    required this.reduceMotion,
    super.key,
  });

  final ScrollController scrollController;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: scrollController,
          child: Opacity(
            opacity: 0.2,
            child: Padding(
              padding: EdgeInsets.all(10.r),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.white, width: 1),
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.center,
                    child: Container(
                      width: 38.r,
                      height: 38.r,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.white, width: 1),
                      ),
                    ),
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Container(
                      width: 30.w,
                      height: 50.h,
                      decoration: const BoxDecoration(
                        border: BorderDirectional(
                          top: BorderSide(color: AppColors.white, width: 1),
                          bottom: BorderSide(color: AppColors.white, width: 1),
                          end: BorderSide(color: AppColors.white, width: 1),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          builder: (context, child) {
            if (reduceMotion || !scrollController.hasClients) return child!;
            final drift = (-scrollController.offset * 0.8)
                .clamp(-24.h, 0.0)
                .toDouble();
            return Transform.translate(offset: Offset(0, drift), child: child);
          },
        ),
      ),
    );
  }
}
