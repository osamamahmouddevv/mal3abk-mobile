import 'package:flutter/widgets.dart';

import 'home_location_header_widget.dart';

class HomeLocationHeaderSliverDelegate extends SliverPersistentHeaderDelegate {
  const HomeLocationHeaderSliverDelegate({required this.extent});

  final double extent;

  @override
  double get minExtent => extent;

  @override
  double get maxExtent => extent;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => HomeLocationHeaderWidget(overlapsContent: overlapsContent);

  @override
  bool shouldRebuild(HomeLocationHeaderSliverDelegate oldDelegate) =>
      extent != oldDelegate.extent;
}
