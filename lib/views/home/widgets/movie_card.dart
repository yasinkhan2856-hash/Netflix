import 'package:flutter/material.dart';
import '../../../app/routes/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../data/models/movie_details_args.dart';
import '../../../data/models/movie_model.dart';
import '../../shared/custom_network_image.dart';
import '../../shared/rating_badge.dart';
import 'package:get/get.dart';

class MovieCard extends StatefulWidget {
  final MovieModel movie;
  final double width;
  final double height;
  final bool showProgress;
  final String? heroTag;

  const MovieCard({
    super.key,
    required this.movie,
    this.width = 135,
    this.height = 200,
    this.showProgress = false,
    this.heroTag,
  });

  @override
  State<MovieCard> createState() => _MovieCardState();
}

class _MovieCardState extends State<MovieCard> {
  bool isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => isPressed = true),
      onTapUp: (_) => setState(() => isPressed = false),
      onTapCancel: () => setState(() => isPressed = false),
      onTap: () {
        Get.toNamed(
          Routes.MOVIE_DETAILS,
          arguments: MovieDetailsArgs(
            movie: widget.movie,
            heroTag: widget.heroTag ?? 'poster_${widget.movie.id}',
          ),
        );
      },
      child: AnimatedScale(
        scale: isPressed ? 0.94 : 1.0,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOutCubic,
        child: Container(
          width: widget.width,
          margin: const EdgeInsets.only(right: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Poster fills the available height of the parent row/cell
              Expanded(child: _buildPoster()),
              const SizedBox(height: 8),

              // Title
              Text(
                widget.movie.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.titleMedium.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),

              // Release Year & Genre
              const SizedBox(height: 2),
              Text(
                '${widget.movie.releaseYear} • ${widget.movie.genres.first}',
                style: AppTypography.labelSmall.copyWith(
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPoster() {
    return Stack(
      fit: StackFit.expand,
      children: [
        Hero(
          tag: widget.heroTag ?? 'poster_${widget.movie.id}',
          child: CustomNetworkImage(
            imageUrl: widget.movie.posterUrl,
            fit: BoxFit.cover,
            borderRadius: BorderRadius.circular(10),
          ),
        ),

        // Original Badge
        if (widget.movie.isOriginal)
          Positioned(
            top: 6,
            left: 6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.primaryRed,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                'N ORIGINAL',
                style: AppTypography.labelSmall.copyWith(
                  color: Colors.white,
                  fontSize: 8,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),

        // IMDb Rating Badge
        Positioned(
          top: 6,
          right: 6,
          child: RatingBadge(rating: widget.movie.rating),
        ),

        // Watch Progress Overlay Bar
        if (widget.showProgress && widget.movie.watchProgress > 0)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(10),
                  bottomRight: Radius.circular(10),
                ),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: widget.movie.watchProgress,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.primaryRed,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
