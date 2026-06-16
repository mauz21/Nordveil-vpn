import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';

/// Configurable shimmer list placeholder for loading states.
class LoadingShimmer extends StatelessWidget {
  /// Creates a shimmer list with configurable count, height, and padding.
  const LoadingShimmer({
    super.key,
    this.itemCount = 6,
    this.itemHeight = 94,
    this.padding = EdgeInsets.zero,
  });

  final int itemCount;
  final double itemHeight;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: padding,
      itemCount: itemCount,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        return Padding(
          padding: EdgeInsets.only(bottom: index == itemCount - 1 ? 0 : 10),
          child: Shimmer.fromColors(
            baseColor: AppColors.shimmerBase,
            highlightColor: AppColors.shimmerHighlight,
            child: Container(
              height: itemHeight,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
              ),
              child: const Column(
                children: [
                  Row(
                    children: [
                      _SkeletonBox(width: 40, height: 40, radius: 12),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _SkeletonBox(width: 140, height: 14, radius: 6),
                            SizedBox(height: 9),
                            _SkeletonBox(width: 96, height: 11, radius: 5),
                          ],
                        ),
                      ),
                      _SkeletonBox(width: 72, height: 34, radius: 12),
                    ],
                  ),
                  SizedBox(height: 14),
                  _SkeletonBox(
                    width: double.infinity,
                    height: 4,
                    radius: 999,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  const _SkeletonBox({
    required this.width,
    required this.height,
    required this.radius,
  });

  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
