import 'package:flutter/material.dart';
import '../../../app/theme/app_typography.dart';
import '../../../data/models/movie_model.dart';
import 'movie_card.dart';
import 'top10_card.dart';

class MovieSectionRow extends StatelessWidget {
  final String title;
  final List<MovieModel> movies;
  final bool isTop10;
  final bool isContinueWatching;
  final String heroTagPrefix;

  const MovieSectionRow({
    super.key,
    required this.title,
    required this.movies,
    this.isTop10 = false,
    this.isContinueWatching = false,
    this.heroTagPrefix = 'poster',
  });

  @override
  Widget build(BuildContext context) {
    if (movies.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: AppTypography.titleLarge.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: Colors.white54,
                size: 14,
              ),
            ],
          ),
        ),
        SizedBox(
          height: isTop10 ? 170 : (isContinueWatching ? 210 : 230),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: movies.length,
            itemBuilder: (context, index) {
              final movie = movies[index];
              if (isTop10) {
                return Top10Card(movie: movie, rank: index + 1);
              }
              return MovieCard(
                movie: movie,
                showProgress: isContinueWatching,
                heroTag: '${heroTagPrefix}_${movie.id}',
              );
            },
          ),
        ),
      ],
    );
  }
}
