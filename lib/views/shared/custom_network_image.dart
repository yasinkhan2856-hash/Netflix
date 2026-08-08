import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../app/theme/app_colors.dart';

class CustomNetworkImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  const CustomNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    Widget imageWidget = CachedNetworkImage(
      imageUrl: imageUrl,
      width: (width != null && width!.isFinite) ? width : null,
      height: (height != null && height!.isFinite) ? height : null,
      fit: fit,
      placeholder: (context, url) => Shimmer.fromColors(
        baseColor: AppColors.cardBackground,
        highlightColor: AppColors.surfaceLight,
        child: Container(
          color: AppColors.cardBackground,
        ),
      ),
      errorWidget: (context, url, error) => Container(
        color: AppColors.surfaceDark,
        child: const Icon(
          Icons.movie_rounded,
          color: AppColors.primaryRed,
          size: 32,
        ),
      ),
    );

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius!,
        child: imageWidget,
      );
    }

    return imageWidget;
  }
}
