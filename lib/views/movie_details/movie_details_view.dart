import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../data/models/actor_model.dart';
import '../../data/models/episode_model.dart';
import '../../data/models/movie_details_args.dart';
import '../../data/models/movie_model.dart';
import '../../viewmodels/movie_details_controller.dart';
import '../home/widgets/movie_card.dart';
import '../shared/custom_network_image.dart';
import '../shared/glass_container.dart';

class MovieDetailsView extends GetView<MovieDetailsController> {
  const MovieDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(MovieDetailsController());

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildBackdropSection(),
                _buildContent(),
                const SizedBox(height: 80),
              ],
            ),
          ),
          _buildTopBar(context),
        ],
      ),
    );
  }

  // ─── Cinematic Backdrop + Poster Hero ───────────────────────────────────
  Widget _buildBackdropSection() {
    final movie = controller.movie;
    return SizedBox(
      height: 480,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Blurred cinematic backdrop
          CustomNetworkImage(
            imageUrl: movie.backdropUrl,
            fit: BoxFit.cover,
          ),
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0x660B0B0B),
                  Colors.transparent,
                  Colors.transparent,
                  Color(0xCC0B0B0B),
                  AppColors.background,
                ],
                stops: [0.0, 0.25, 0.5, 0.8, 1.0],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          // Poster with Hero flight
          Positioned(
            left: 20,
            bottom: 28,
            child: Hero(
              tag: controller.heroTag,
              child: CustomNetworkImage(
                imageUrl: movie.posterUrl,
                width: 128,
                height: 185,
                fit: BoxFit.cover,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          // N Original badge
          if (movie.isOriginal)
            Positioned(
              top: 12,
              left: 16,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryRed,
                  borderRadius: BorderRadius.circular(6),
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
            ),
        ],
      ),
    );
  }

  // ─── Main Content ───────────────────────────────────────────────────────
  Widget _buildContent() {
    final movie = controller.movie;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          // Title
          Text(
            movie.title,
            style: AppTypography.displayLarge.copyWith(fontSize: 26),
          ),
          const SizedBox(height: 10),
          // Metadata: rating / year / duration / HD
          Row(
            children: [
              const Icon(Icons.star_rounded, color: AppColors.imdbGold, size: 18),
              const SizedBox(width: 4),
              Text(
                movie.rating.toStringAsFixed(1),
                style: AppTypography.titleMedium.copyWith(
                  color: AppColors.imdbGold,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 12),
              Text(movie.releaseYear, style: AppTypography.bodyLarge),
              const SizedBox(width: 12),
              Text(movie.duration, style: AppTypography.bodyLarge),
              const SizedBox(width: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white38),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '4K HDR',
                  style: AppTypography.labelSmall.copyWith(
                    color: Colors.white70,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Genre chips
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: movie.genres
                .map(
                  (g) => GlassContainer(
                    borderRadius: BorderRadius.circular(16),
                    opacity: 0.2,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    child: Text(
                      g,
                      style: AppTypography.labelSmall.copyWith(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 20),
          _buildActionButtons(movie),
          const SizedBox(height: 24),
          _buildDescription(movie),
          const SizedBox(height: 24),
          // Cast
          Text('Cast', style: AppTypography.titleLarge),
          const SizedBox(height: 12),
          SizedBox(
            height: 150,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: movie.cast.length,
              separatorBuilder: (_, __) => const SizedBox(width: 14),
              itemBuilder: (context, index) => _ActorCard(actor: movie.cast[index]),
            ),
          ),
          const SizedBox(height: 24),
          // Facts row
          _buildFacts(movie),
          const SizedBox(height: 24),
          // Episodes
          if (movie.episodes.isNotEmpty) ...[
            _buildEpisodes(movie.episodes),
            const SizedBox(height: 24),
          ],
          // More Like This
          Text('More Like This', style: AppTypography.titleLarge),
          const SizedBox(height: 12),
          SizedBox(
            height: 220,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: controller.relatedMovies.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) => MovieCard(
                movie: controller.relatedMovies[index],
                heroTag: 'detail_related_${controller.relatedMovies[index].id}',
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Action Buttons ─────────────────────────────────────────────────────
  Widget _buildActionButtons(MovieModel movie) {
    return Row(
      children: [
        // Watch Now - White Button with Ripple
        Expanded(
          flex: 2,
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () {
                Get.toNamed(
                  Routes.VIDEO_PLAYER,
                  arguments: MovieDetailsArgs(movie: movie, heroTag: ''),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.play_arrow_rounded,
                        color: Colors.black, size: 26),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Watch Now',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.titleMedium.copyWith(
                          color: Colors.black,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        // Play Trailer - Glass with Ripple
        Expanded(
          flex: 2,
          child: GlassContainer(
            borderRadius: BorderRadius.circular(10),
            opacity: 0.25,
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: _openTrailer,
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.play_circle_outline_rounded,
                          color: Colors.white, size: 24),
                      SizedBox(width: 6),
                      Text(
                        'Trailer',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        // Download
        Expanded(
          child: Obx(() {
            final downloading = controller.isDownloading.value;
            return GlassContainer(
              borderRadius: BorderRadius.circular(10),
              opacity: 0.25,
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: controller.startDownload,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: downloading
                        ? Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: TweenAnimationBuilder<double>(
                              tween: Tween(
                                begin: 0,
                                end: controller.downloadProgress.value,
                              ),
                              duration: const Duration(milliseconds: 300),
                              builder: (context, value, child) =>
                                  LinearProgressIndicator(
                                value: value,
                                backgroundColor: Colors.white12,
                                color: AppColors.primaryRed,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          )
                        : Icon(
                            movie.isDownloaded
                                ? Icons.check_rounded
                                : Icons.download_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(width: 10),
        // Watchlist
        Expanded(
          child: Obx(
            () => GlassContainer(
              borderRadius: BorderRadius.circular(10),
              opacity: 0.25,
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: controller.toggleWatchlist,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Icon(
                      controller.isInWatchlist
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: controller.isInWatchlist
                          ? AppColors.primaryRed
                          : Colors.white,
                      size: 24,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ─── Description ────────────────────────────────────────────────────────
  Widget _buildDescription(MovieModel movie) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Story',
          style: AppTypography.titleLarge,
        ),
        const SizedBox(height: 8),
        Obx(
          () => AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            child: Text(
              movie.description,
              maxLines: controller.expandedDescription.value ? null : 3,
              overflow: controller.expandedDescription.value
                  ? null
                  : TextOverflow.ellipsis,
              style: AppTypography.bodyLarge,
            ),
          ),
        ),
        GestureDetector(
          onTap: () => controller.expandedDescription.value =
              !controller.expandedDescription.value,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(
              controller.expandedDescription.value
                  ? 'Show less'
                  : 'Show more',
              style: AppTypography.titleMedium.copyWith(
                color: AppColors.textMuted,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ─── Facts (Director / Languages) ───────────────────────────────────────
  Widget _buildFacts(MovieModel movie) {
    return GlassContainer(
      opacity: 0.15,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _factRow('Director', movie.director),
          const SizedBox(height: 10),
          _factRow('Release Year', movie.releaseYear),
          const SizedBox(height: 10),
          _factRow('Runtime', movie.duration),
          const SizedBox(height: 10),
          _factRow('Languages', movie.languages.join(', ')),
        ],
      ),
    );
  }

  Widget _factRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110,
          child: Text(
            label,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textMuted,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: AppTypography.bodyMedium.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  // ─── Episodes ───────────────────────────────────────────────────────────
  Widget _buildEpisodes(List<EpisodeModel> episodes) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Episodes', style: AppTypography.titleLarge),
        const SizedBox(height: 12),
        ...episodes.map((episode) => _EpisodeTile(episode: episode)),
      ],
    );
  }

  // ─── Trailer Bottom Sheet ───────────────────────────────────────────────
  void _openTrailer() {
    Get.bottomSheet(
      _TrailerSheet(movie: controller.movie),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.8),
    );
  }

  // ─── Top Bar ────────────────────────────────────────────────────────────
  Widget _buildTopBar(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: GlassContainer(
        blur: 20,
        opacity: 0.3,
        borderRadius: BorderRadius.zero,
        border: Border.all(color: Colors.transparent),
        padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + 6,
          bottom: 8,
          left: 8,
          right: 8,
        ),
        child: Row(
          children: [
            IconButton(
              onPressed: () => Get.back(),
              icon: const Icon(Icons.arrow_back_ios_new_rounded,
                  color: Colors.white, size: 22),
            ),
            const Spacer(),
            IconButton(
              onPressed: () {
                Get.snackbar(
                  'MovieBox',
                  'Link copied to clipboard',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: const Color(0xDD111111),
                  colorText: Colors.white,
                  duration: const Duration(seconds: 2),
                );
              },
              icon: const Icon(Icons.share_rounded, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 4),
            IconButton(
              onPressed: () {},
              icon: const Icon(Icons.more_vert_rounded,
                  color: Colors.white, size: 22),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Actor Card ───────────────────────────────────────────────────────────
class _ActorCard extends StatelessWidget {
  final ActorModel actor;

  const _ActorCard({required this.actor});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 86,
      child: Column(
        children: [
          Container(
            width: 76,
            height: 76,
            padding: const EdgeInsets.all(2.5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.primaryGradient,
            ),
            child: ClipOval(
              child: CustomNetworkImage(
                imageUrl: actor.imageUrl,
                width: 71,
                height: 71,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            actor.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppTypography.bodyMedium.copyWith(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            actor.role,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.labelSmall.copyWith(fontSize: 10),
          ),
        ],
      ),
    );
  }
}

// ─── Episode Tile ─────────────────────────────────────────────────────────
class _EpisodeTile extends StatefulWidget {
  final EpisodeModel episode;

  const _EpisodeTile({required this.episode});

  @override
  State<_EpisodeTile> createState() => _EpisodeTileState();
}

class _EpisodeTileState extends State<_EpisodeTile> {
  bool isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => isPressed = true),
      onTapUp: (_) => setState(() => isPressed = false),
      onTapCancel: () => setState(() => isPressed = false),
      child: AnimatedScale(
        scale: isPressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CustomNetworkImage(
                  imageUrl: widget.episode.thumbnailUrl,
                  width: 150,
                  height: 88,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.episode.title,
                      style: AppTypography.titleMedium.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${widget.episode.duration} • Episode ${widget.episode.episodeNumber}',
                      style: AppTypography.labelSmall.copyWith(fontSize: 11),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.episode.overview,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodyMedium.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.play_circle_fill_rounded,
                  color: Colors.white38, size: 26),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Trailer Bottom Sheet ─────────────────────────────────────────────────
class _TrailerSheet extends StatelessWidget {
  final MovieModel movie;

  const _TrailerSheet({required this.movie});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: MediaQuery.of(context).size.height * 0.3),
      child: Column(
        children: [
          // Grab handle
          Container(
            width: 44,
            height: 5,
            decoration: BoxDecoration(
              color: Colors.white38,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CustomNetworkImage(
                    imageUrl: movie.backdropUrl,
                    fit: BoxFit.cover,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.black.withOpacity(0.2),
                          Colors.black.withOpacity(0.75),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                  Center(
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primaryRed,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryRed.withOpacity(0.6),
                            blurRadius: 30,
                            spreadRadius: 4,
                          ),
                        ],
                      ),
                      child: const Padding(
                        padding: EdgeInsets.all(22),
                        child: Icon(Icons.play_arrow_rounded,
                            color: Colors.white, size: 40),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 20,
                    right: 20,
                    bottom: 18,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          movie.title,
                          style: AppTypography.titleLarge.copyWith(
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Official Trailer • ${movie.duration}',
                          style: AppTypography.labelSmall.copyWith(
                            color: Colors.white70,
                          ),
                        ),
                      ],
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
