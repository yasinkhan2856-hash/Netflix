import 'package:flutter/material.dart' hide SearchController;
import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../data/models/movie_details_args.dart';
import '../../data/models/movie_model.dart';
import '../../viewmodels/home_controller.dart';
import '../../viewmodels/search_controller.dart';
import '../home/widgets/movie_card.dart';
import '../shared/custom_network_image.dart';
import '../shared/glass_container.dart';
import '../shared/rating_badge.dart';

class SearchView extends GetView<SearchController> {
  const SearchView({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(SearchController());
    Get.put(HomeController());

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Column(
              children: [
                _buildSearchHeader(),
                const SizedBox(height: 4),
                Expanded(
                  child: Obx(
                    () => controller.searchQuery.value.trim().isEmpty
                        ? _buildDiscoverContent(context)
                        : _buildResults(),
                  ),
                ),
              ],
            ),
            // Voice Search Overlay
            Obx(
              () => controller.isVoiceActive.value
                  ? _buildVoiceOverlay()
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Search Header ──────────────────────────────────────────────────────
  Widget _buildSearchHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: GlassContainer(
              blur: 18,
              opacity: 0.35,
              borderRadius: BorderRadius.circular(28),
              child: TextField(
                autofocus: false,
                onChanged: controller.updateQuery,
                style: AppTypography.bodyLarge.copyWith(color: Colors.white),
                cursorColor: AppColors.primaryRed,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search movies, genres, actors...',
                  hintStyle: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textMuted,
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.textSecondary,
                  ),
                  suffixIcon: Obx(
                    () => controller.searchQuery.value.isEmpty
                        ? const SizedBox.shrink()
                        : IconButton(
                            onPressed: controller.clearQuery,
                            icon: const Icon(
                              Icons.close_rounded,
                              color: AppColors.textSecondary,
                            ),
                          ),
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          // Voice Search Button with Pulse Animation
          Obx(
            () => GestureDetector(
              onTap: controller.startVoiceSearch,
              child: AnimatedScale(
                scale: controller.isVoiceActive.value ? 1.25 : 1.0,
                duration: const Duration(milliseconds: 200),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: controller.isVoiceActive.value
                        ? AppColors.primaryGradient
                        : null,
                    color: controller.isVoiceActive.value
                        ? null
                        : AppColors.primaryRed,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryRed.withOpacity(
                          controller.isVoiceActive.value ? 0.9 : 0.4,
                        ),
                        blurRadius: 16,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.mic_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Discover Content (default) ─────────────────────────────────────────
  Widget _buildDiscoverContent(BuildContext context) {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 100),
      children: [
        _sectionTitle('Trending Searches'),
        Obx(
          () => SizedBox(
            height: 42,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: controller.trendingSearches.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final term = controller.trendingSearches[index];
                return GestureDetector(
                  onTap: () => controller.updateQuery(term),
                  child: GlassContainer(
                    borderRadius: BorderRadius.circular(22),
                    opacity: 0.2,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.trending_up_rounded,
                          color: AppColors.primaryRed,
                          size: 18,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          term,
                          style: AppTypography.bodyMedium.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 20),
        _sectionTitle('Popular Actors'),
        SizedBox(
          height: 130,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: controller.popularActors.length,
            itemBuilder: (context, index) {
              final actor = controller.popularActors[index];
              return GestureDetector(
                onTap: () => controller.updateQuery(actor.name),
                child: Container(
                  width: 92,
                  margin: const EdgeInsets.only(right: 12),
                  child: Column(
                    children: [
                      Container(
                        width: 76,
                        height: 76,
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppColors.primaryGradient,
                        ),
                        child: ClipOval(
                          child: CustomNetworkImage(
                            imageUrl: actor.imageUrl,
                            width: 70,
                            height: 70,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        actor.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: AppTypography.labelSmall.copyWith(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 20),
        _sectionTitle('Categories'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: controller.categories
                .map(
                  (category) => _CategoryChip(
                    label: category,
                    onTap: () => controller.searchCategory(category),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 20),
        _sectionTitle('Recommended for You'),
        Obx(
          () => GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 0.52,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: controller.recommended.length,
            itemBuilder: (context, index) => MovieCard(
              movie: controller.recommended[index],
              width: double.infinity,
              height: double.infinity,
              heroTag: 'search_grid_${controller.recommended[index].id}',
            ),
          ),
        ),
      ],
    );
  }

  // ─── Search Results ─────────────────────────────────────────────────────
  Widget _buildResults() {
    final results = controller.results;
    return results.isEmpty
        ? Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.movie_filter_rounded,
                  color: AppColors.textMuted,
                  size: 56,
                ),
                const SizedBox(height: 12),
                Text(
                  'No results found',
                  style: AppTypography.titleMedium.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Try a different search term',
                  style: AppTypography.bodyMedium,
                ),
              ],
            ),
          )
        : ListView.separated(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            itemCount: results.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) => _SearchResultTile(
              movie: results[index],
            ),
          );
  }

  // ─── Voice Search Overlay ───────────────────────────────────────────────
  Widget _buildVoiceOverlay() {
    return Positioned.fill(
      child: ColoredBox(
        color: AppColors.background.withOpacity(0.96),
        child: Center(
          child: Obx(
            () => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Pulsing Mic
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.6, end: 1.0),
                  duration: const Duration(milliseconds: 700),
                  curve: Curves.easeInOut,
                  builder: (context, value, child) {
                    return Container(
                      width: 120 * value,
                      height: 120 * value,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primaryRed.withOpacity(0.15),
                        border: Border.all(
                          color: AppColors.primaryRed.withOpacity(0.6),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryRed.withOpacity(0.5),
                            blurRadius: 30,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.mic_rounded,
                        color: Colors.white,
                        size: 48,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 28),
                Text(
                  controller.voiceText.value,
                  style: AppTypography.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'Say "play cyberpunk 2099"',
                  style: AppTypography.bodyMedium,
                ),
                const SizedBox(height: 32),
                TextButton(
                  onPressed: controller.cancelVoiceSearch,
                  child: Text(
                    'Cancel',
                    style: AppTypography.titleMedium.copyWith(
                      color: AppColors.primaryRed,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Text(
        title,
        style: AppTypography.titleLarge.copyWith(fontSize: 18),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _CategoryChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryRed.withOpacity(0.3),
              blurRadius: 12,
            ),
          ],
        ),
        child: Text(
          label,
          style: AppTypography.bodyMedium.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _SearchResultTile extends StatelessWidget {
  final MovieModel movie;

  const _SearchResultTile({required this.movie});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.toNamed(
        Routes.MOVIE_DETAILS,
        arguments: MovieDetailsArgs(
          movie: movie,
          heroTag: 'search_result_${movie.id}',
        ),
      ),
      child: Row(
        children: [
          Hero(
            tag: 'search_result_${movie.id}',
            child: CustomNetworkImage(
              imageUrl: movie.posterUrl,
              width: 92,
              height: 128,
              fit: BoxFit.cover,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  movie.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.titleLarge.copyWith(fontSize: 16),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    RatingBadge(rating: movie.rating, iconSize: 12),
                    const SizedBox(width: 8),
                    Text(
                      movie.releaseYear,
                      style: AppTypography.labelSmall.copyWith(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  movie.genres.join(' • '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodyMedium.copyWith(fontSize: 12),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    if (movie.isOriginal) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryRed,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'N',
                          style: AppTypography.labelSmall.copyWith(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Text(
                      movie.duration,
                      style: AppTypography.bodyMedium.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Icon(
            Icons.play_circle_outline_rounded,
            color: AppColors.textMuted,
            size: 28,
          ),
        ],
      ),
    );
  }
}
