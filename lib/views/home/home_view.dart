import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../app/routes/app_routes.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../viewmodels/home_controller.dart';
import '../../viewmodels/main_navigation_controller.dart';
import '../shared/glass_container.dart';
import 'widgets/featured_banner.dart';
import 'widgets/movie_section_row.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(HomeController());
    final navController = Get.find<MainNavigationController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Scrollable Body
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                const FeaturedBanner(),
                const SizedBox(height: 10),

                // Continue Watching Section
                Obx(() => MovieSectionRow(
                      title: 'Continue Watching for Alex',
                      movies: controller.continueWatching,
                      isContinueWatching: true,
                      heroTagPrefix: 'home_continue',
                    )),

                // Trending Now
                Obx(() => MovieSectionRow(
                      title: 'Trending Now',
                      movies: controller.getByCategory('Trending Now'),
                      heroTagPrefix: 'home_trending',
                    )),

                // Top 10 Movies
                Obx(() => MovieSectionRow(
                      title: 'Top 10 Movies in US Today',
                      movies: controller.top10Movies,
                      isTop10: true,
                    )),

                // Only on MovieBox (Originals)
                Obx(() => MovieSectionRow(
                      title: 'Only on MovieBox',
                      movies: controller.getByCategory('Only on MovieBox'),
                      heroTagPrefix: 'home_originals',
                    )),

                // Popular Movies
                Obx(() => MovieSectionRow(
                      title: 'Popular Movies',
                      movies: controller.getByCategory('Popular Movies'),
                      heroTagPrefix: 'home_popular',
                    )),

                // New Releases
                Obx(() => MovieSectionRow(
                      title: 'New Releases',
                      movies: controller.getByCategory('New Releases'),
                      heroTagPrefix: 'home_new',
                    )),

                // Action
                Obx(() => MovieSectionRow(
                      title: 'Action & Thrillers',
                      movies: controller.getByCategory('Action'),
                      heroTagPrefix: 'home_action',
                    )),

                // Comedy
                Obx(() => MovieSectionRow(
                      title: 'Comedies',
                      movies: controller.getByCategory('Comedy'),
                      heroTagPrefix: 'home_comedy',
                    )),

                // Drama
                Obx(() => MovieSectionRow(
                      title: 'Critically Acclaimed Dramas',
                      movies: controller.getByCategory('Drama'),
                      heroTagPrefix: 'home_drama',
                    )),

                // Sci-Fi
                Obx(() => MovieSectionRow(
                      title: 'Sci-Fi & Cyberpunk',
                      movies: controller.getByCategory('Sci-Fi'),
                      heroTagPrefix: 'home_scifi',
                    )),

                // Horror
                Obx(() => MovieSectionRow(
                      title: 'Horror & Nightmares',
                      movies: controller.getByCategory('Horror'),
                      heroTagPrefix: 'home_horror',
                    )),

                // Animation
                Obx(() => MovieSectionRow(
                      title: 'Animation & Anime',
                      movies: controller.getByCategory('Animation'),
                      heroTagPrefix: 'home_animation',
                    )),

                // TV Shows
                Obx(() => MovieSectionRow(
                      title: 'TV Shows & Series',
                      movies: controller.getByCategory('TV Shows'),
                      heroTagPrefix: 'home_tv',
                    )),

                const SizedBox(height: 100),
              ],
            ),
          ),

          // Glassmorphic Top App Bar
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: GlassContainer(
              blur: 20,
              opacity: 0.4,
              borderRadius: BorderRadius.zero,
              border: const Border(
                bottom: BorderSide(color: AppColors.glassBorder, width: 0.5),
              ),
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 8,
                bottom: 12,
                left: 16,
                right: 16,
              ),
              child: Row(
                children: [
                  // N Logo
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.primaryRed,
                      borderRadius: BorderRadius.circular(6),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryRed.withOpacity(0.6),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        'N',
                        style: AppTypography.displayLarge.copyWith(
                          fontSize: 20,
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'MOVIEBOX',
                    style: AppTypography.titleLarge.copyWith(
                      letterSpacing: 2.0,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),

                  // Notifications Icon with Badge
                  Stack(
                    children: [
                      IconButton(
                        onPressed: () {
                          Get.toNamed(Routes.NOTIFICATIONS);
                        },
                        icon: const Icon(
                          Icons.notifications_none_rounded,
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                      Obx(() {
                        final count = navController.unreadNotifications.value;
                        if (count == 0) return const SizedBox.shrink();
                        return Positioned(
                          right: 8,
                          top: 8,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: AppColors.primaryRed,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '$count',
                              style: AppTypography.labelSmall.copyWith(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                  const SizedBox(width: 4),

                  // Profile Icon
                  GestureDetector(
                    onTap: () {
                      navController.changePage(4); // Navigate to Profile tab
                    },
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.primaryRed, width: 1.5),
                        image: const DecorationImage(
                          image: NetworkImage(
                            'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=200&auto=format&fit=crop&q=80',
                          ),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
