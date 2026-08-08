import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/routes/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../data/models/movie_details_args.dart';
import '../../../data/models/movie_model.dart';
import '../../shared/custom_network_image.dart';

class Top10Card extends StatelessWidget {
  final MovieModel movie;
  final int rank;

  const Top10Card({
    super.key,
    required this.movie,
    required this.rank,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Get.toNamed(
          Routes.MOVIE_DETAILS,
          arguments: MovieDetailsArgs(
            movie: movie,
            heroTag: 'top10_poster_${movie.id}',
          ),
        );
      },
      child: Container(
        width: 170,
        margin: const EdgeInsets.only(right: 12),
        child: Stack(
          children: [
            // Rank Number on Left
            Positioned(
              left: -5,
              bottom: -15,
              child: ShaderMask(
                shaderCallback: (bounds) => AppColors.top10RankGradient.createShader(bounds),
                child: Text(
                  '$rank',
                  style: AppTypography.displayLarge.copyWith(
                    fontSize: 105,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    height: 1.0,
                  ),
                ),
              ),
            ),

            // Poster Image on Right
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              child: Hero(
                tag: 'top10_poster_${movie.id}',
                child: CustomNetworkImage(
                  imageUrl: movie.posterUrl,
                  width: 110,
                  height: 165,
                  fit: BoxFit.cover,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
