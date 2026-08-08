import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../data/models/movie_model.dart';
import '../../viewmodels/home_controller.dart';
import '../../viewmodels/main_navigation_controller.dart';
import '../home/widgets/movie_card.dart';
import '../shared/custom_network_image.dart';
import '../shared/glass_container.dart';
import '../shared/rating_badge.dart';

class ProfileView extends GetView<HomeController> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(HomeController());

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Obx(
          () {
            final history = controller.allMovies.take(4).toList();
            return ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 100),
              children: [
                _buildHeader(),
                const SizedBox(height: 20),
                if (controller.continueWatching.isNotEmpty) ...[
                  _sectionTitle('Continue Watching'),
                  SizedBox(
                    height: 210,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: controller.continueWatching.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, index) => MovieCard(
                        movie: controller.continueWatching[index],
                        showProgress: true,
                        heroTag:
                            'profile_cont_${controller.continueWatching[index].id}',
                      ),
                    ),
                  ),
                ],
                _sectionTitle('Favorite Genres'),
                _buildGenreChips(),
                _sectionTitle('Watch History'),
                ...history.map((m) => _HistoryTile(movie: m)),
                const SizedBox(height: 10),
                _buildMenuTiles(),
              ],
            );
          },
        ),
      ),
    );
  }

  // ─── Profile Header ─────────────────────────────────────────────────────
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
      child: Column(
        children: [
          // Large Profile Picture with rotating red ring
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.9, end: 1.0),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutBack,
            builder: (context, value, child) => Transform.scale(
              scale: value,
              child: Container(
                width: 128,
                height: 128,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const SweepGradient(
                    colors: [
                      AppColors.primaryRed,
                      AppColors.secondaryRed,
                      AppColors.darkRed,
                      AppColors.primaryRed,
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryRed.withOpacity(0.4),
                      blurRadius: 30,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: ClipOval(
                  child: CustomNetworkImage(
                    imageUrl:
                        'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=400&auto=format&fit=crop&q=80',
                    width: 120,
                    height: 120,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Alex Morgan',
            style: AppTypography.displayMedium.copyWith(fontSize: 24),
          ),
          const SizedBox(height: 6),
          GlassContainer(
            borderRadius: BorderRadius.circular(20),
            opacity: 0.25,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.workspace_premium_rounded,
                  color: AppColors.imdbGold,
                  size: 16,
                ),
                const SizedBox(width: 6),
                Text(
                  'PREMIUM • 4K MEMBER',
                  style: AppTypography.labelSmall.copyWith(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Favorite Genre Chips ───────────────────────────────────────────────
  Widget _buildGenreChips() {
    final genres = ['Sci-Fi', 'Action', 'Drama', 'Animation', 'Thriller'];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: genres
            .map(
              (g) => GlassContainer(
                borderRadius: BorderRadius.circular(20),
                opacity: 0.2,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.favorite_rounded,
                      color: AppColors.primaryRed,
                      size: 14,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      g,
                      style: AppTypography.labelSmall.copyWith(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
      child: Text(
        title,
        style: AppTypography.titleLarge.copyWith(fontSize: 18),
      ),
    );
  }

  // ─── Menu Tiles (Downloads / Settings) ──────────────────────────────────
  Widget _buildMenuTiles() {
    final navController = Get.find<MainNavigationController>();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          _MenuTile(
            icon: Icons.download_rounded,
            title: 'Downloads',
            subtitle: '${controller.allMovies.where((m) => m.isDownloaded).length} movies available offline',
            onTap: () => navController.changePage(3),
          ),
          const SizedBox(height: 10),
          _MenuTile(
            icon: Icons.settings_rounded,
            title: 'Settings',
            subtitle: 'Playback, language & more',
            onTap: () => Get.toNamed(Routes.SETTINGS),
          ),
          const SizedBox(height: 10),
          _MenuTile(
            icon: Icons.logout_rounded,
            title: 'Sign Out',
            subtitle: '',
            red: true,
            onTap: () {
              Get.snackbar(
                'MovieBox',
                'Signed out (demo)',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: const Color(0xDD111111),
                colorText: Colors.white,
                duration: const Duration(seconds: 2),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ─── History Tile ─────────────────────────────────────────────────────────
class _HistoryTile extends StatelessWidget {
  final MovieModel movie;

  const _HistoryTile({required this.movie});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white10),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: CustomNetworkImage(
                imageUrl: movie.posterUrl,
                width: 64,
                height: 90,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    movie.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.titleMedium.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      RatingBadge(rating: movie.rating, iconSize: 12),
                      const SizedBox(width: 8),
                      Text(
                        '${movie.releaseYear} • ${movie.genres.first}',
                        style: AppTypography.labelSmall.copyWith(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: LinearProgressIndicator(
                            value: movie.watchProgress,
                            backgroundColor: Colors.white10,
                            color: AppColors.primaryRed,
                            minHeight: 5,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${(movie.watchProgress * 100).toStringAsFixed(0)}%',
                        style: AppTypography.labelSmall.copyWith(
                          fontSize: 10,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.play_circle_outline_rounded,
              color: Colors.white38,
              size: 28,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Menu Tile ────────────────────────────────────────────────────────────
class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool red;
  final VoidCallback onTap;

  const _MenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.red = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white10),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: red
                    ? AppColors.primaryRed.withOpacity(0.15)
                    : AppColors.primaryRed.withOpacity(0.12),
              ),
              child: Icon(
                icon,
                color: red ? AppColors.primaryRed : Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.titleMedium.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: red ? AppColors.primaryRed : Colors.white,
                    ),
                  ),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.labelSmall.copyWith(fontSize: 11),
                    ),
                  ],
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: red ? AppColors.primaryRed : AppColors.textMuted,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}
