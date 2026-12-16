import 'package:flutter/widgets.dart';

import '../animations/app_animations.dart';
import '../styles/app_colors.dart';
import 'spinning_ball_widget.dart';

class Mal3abakLoadingWidget extends StatelessWidget {
  const Mal3abakLoadingWidget({super.key});

  @override
  Widget build(BuildContext context) => Align(
    widthFactor: 1,
    heightFactor: 1,
    child: TickerMode(
      enabled: !AppAnimations.isReduced(context),
      child: const SpinningBallWidget(
        size: 16,
        patternColor: AppColors.brandNavy,
      ),
    ),
  );
}
