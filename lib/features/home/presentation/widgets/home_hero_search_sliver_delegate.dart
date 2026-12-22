import 'package:flutter/widgets.dart';

import 'home_hero_search_card_widget.dart';

class HomeHeroSearchSliverDelegate extends SliverPersistentHeaderDelegate {
  const HomeHeroSearchSliverDelegate({
    required this.expandedExtent,
    required this.collapsedExtent,
    required this.reduceMotion,
  });

  final double expandedExtent;
  final double collapsedExtent;
  final bool reduceMotion;

  @override
  double get minExtent => collapsedExtent;

  @override
  double get maxExtent => expandedExtent;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final travel = expandedExtent - collapsedExtent;
    final progress = travel <= 0
        ? 1.0
        : (shrinkOffset / travel).clamp(0.0, 1.0);
    return SizedBox.expand(
      child: HomeHeroSearchCardWidget(
        collapseProgress: progress,
        reduceMotion: reduceMotion,
      ),
    );
  }

  @override
  bool shouldRebuild(HomeHeroSearchSliverDelegate oldDelegate) =>
      expandedExtent != oldDelegate.expandedExtent ||
      collapsedExtent != oldDelegate.collapsedExtent ||
      reduceMotion != oldDelegate.reduceMotion;
}
