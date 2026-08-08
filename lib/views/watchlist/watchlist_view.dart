import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../data/models/movie_model.dart';
import '../../viewmodels/home_controller.dart';
import '../home/widgets/movie_card.dart';
import '../shared/glass_container.dart';

class WatchlistView extends GetView<HomeController> {
  const WatchlistView({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(HomeController());

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Obx(
          () {
            final savedMovies = controller.allMovies
                .where((m) => controller.isInWatchlist(m.id))
                .toList();
            final favorites = savedMovies
                .where((m) => m.rating >= 9)
                .toList();
            final continueWatching = controller.continueWatching;

            return ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 100),
              children: [
                _buildHeader(savedMovies.length),
                if (savedMovies.isEmpty)
                  _buildEmptyState()
                else ...[
                  if (continueWatching.isNotEmpty) ...[
                    _sectionTitle('Continue Watching'),
                    _horizontalRow(
                      movies: continueWatching,
                      showProgress: true,
                      tagPrefix: 'watchlist_cont',
                    ),
                  ],
                  _sectionTitle('My List'),
                  _horizontalRow(movies: savedMovies, tagPrefix: 'watchlist_list'),
                  if (favorites.isNotEmpty) ...[
                    _sectionTitle('Favorites'),
                    _horizontalRow(movies: favorites, tagPrefix: 'watchlist_fav'),
                  ],
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 4),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'My List',
                style: AppTypography.displayMedium.copyWith(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '$count movies saved',
                style: AppTypography.bodyMedium,
              ),
            ],
          ),
          const Spacer(),
          GlassContainer(
            borderRadius: BorderRadius.circular(30),
            opacity: 0.25,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              children: [
                const Icon(
                  Icons.favorite_rounded,
                  color: AppColors.primaryRed,
                  size: 18,
                ),
                const SizedBox(width: 6),
                Text(
                  '$count',
                  style: AppTypography.titleMedium.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.only(top: 90),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.8, end: 1.0),
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutBack,
              builder: (context, value, child) => Transform.scale(
                scale: value,
                child: Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppColors.primaryGradient,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryRed.withOpacity(0.4),
                        blurRadius: 30,
                        spreadRadius: 6,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.favorite_border_rounded,
                    color: Colors.white,
                    size: 48,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Your list is empty',
              style: AppTypography.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Tap the heart on any movie to save it here',
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium,
            ),
          ],
        ),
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

  Widget _horizontalRow({
    required List<MovieModel> movies,
    bool showProgress = false,
    String tagPrefix = 'watchlist_poster',
  }) {
    return SizedBox(
      height: showProgress ? 210 : 230,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: movies.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) => MovieCard(
          movie: movies[index],
          showProgress: showProgress,
          heroTag: '${tagPrefix}_${movies[index].id}',
        ),
      ),
    );
  }
}
