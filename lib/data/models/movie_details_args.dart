import 'movie_model.dart';

class MovieDetailsArgs {
  final MovieModel movie;
  final String heroTag;

  const MovieDetailsArgs({
    required this.movie,
    required this.heroTag,
  });
}
