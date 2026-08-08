import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/routes/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../viewmodels/home_controller.dart';
import '../../shared/custom_network_image.dart';
import '../../shared/glass_container.dart';
import '../../shared/rating_badge.dart';

class FeaturedBanner extends GetView<HomeController> {
  const FeaturedBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.featuredMovies.isEmpty) return const SizedBox.shrink();

      final movie = controller.featuredMovies[controller.activeBannerIndex.value];

      return SizedBox(
        height: 520,
        child: Stack(
          children: [
            // Auto-sliding Zoom Backdrop Image
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 1000),
              child: AnimatedBuilder(
                key: ValueKey(movie.id),
                animation: controller.zoomController,
                builder: (context, child) {
                  final scale = 1.0 + (controller.zoomController.value * 0.08);
                  return Transform.scale(
                    scale: scale,
                    child: child,
                  );
                },
                child: SizedBox.expand(
                  child: CustomNetworkImage(
                    imageUrl: movie.backdropUrl,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),

            // Top Header Gradient Overlay
            Container(
              height: 140,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.black87, Colors.transparent],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),

            // Bottom Backdrop Fade Gradient
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: AppColors.heroOverlayGradient,
                ),
              ),
            ),

            // Banner Content Overlay
            Positioned(
              bottom: 20,
              left: 16,
              right: 16,
              child: Column(
                children: [
                  // N Original Tag
                  if (movie.isOriginal) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.primaryRed,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'N  O R I G I N A L',
                            style: AppTypography.labelSmall.copyWith(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 2.0,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Title
                  Text(
                    movie.title,
                    textAlign: TextAlign.center,
                    style: AppTypography.displayLarge.copyWith(
                      fontSize: 28,
                      shadows: [
                        const Shadow(
                          color: Colors.black,
                          blurRadius: 12,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Metadata Row: Rating • Genre • Year • Duration
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      RatingBadge(rating: movie.rating),
                      const SizedBox(width: 10),
                      Text(
                        '${movie.releaseYear}  •  ${movie.genres.take(2).join(' / ')}  •  ${movie.duration}',
                        style: AppTypography.bodyMedium.copyWith(
                          color: Colors.white70,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Buttons Row: Play & My List
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Play Button
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Get.toNamed(Routes.VIDEO_PLAYER, arguments: movie);
                          },
                          icon: const Icon(Icons.play_arrow_rounded, color: Colors.black, size: 28),
                          label: Text(
                            'Play',
                            style: AppTypography.titleMedium.copyWith(
                              color: Colors.black,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),

                      // My List Button
                      Expanded(
                        child: Obx(() {
                          final inList = controller.isInWatchlist(movie.id);
                          return GlassContainer(
                            borderRadius: BorderRadius.circular(8),
                            opacity: 0.3,
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () => controller.toggleWatchlist(movie.id),
                                borderRadius: BorderRadius.circular(8),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        inList ? Icons.check_rounded : Icons.add_rounded,
                                        color: Colors.white,
                                        size: 24,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'My List',
                                        style: AppTypography.titleMedium.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Banner Indicator Dots
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      controller.featuredMovies.length,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: controller.activeBannerIndex.value == index ? 20 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: controller.activeBannerIndex.value == index
                              ? AppColors.primaryRed
                              : Colors.white24,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }
}
