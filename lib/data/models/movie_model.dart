import 'actor_model.dart';
import 'episode_model.dart';

class MovieModel {
  final String id;
  final String title;
  final String posterUrl;
  final String backdropUrl;
  final double rating;
  final String releaseYear;
  final String duration;
  final String director;
  final String description;
  final List<String> genres;
  final List<String> languages;
  final List<ActorModel> cast;
  final List<EpisodeModel> episodes;
  final bool isOriginal;
  final int? top10Rank;
  final double watchProgress; // 0.0 to 1.0
  final bool isDownloaded;
  final String downloadSize;
  final List<String> categories;

  const MovieModel({
    required this.id,
    required this.title,
    required this.posterUrl,
    required this.backdropUrl,
    required this.rating,
    required this.releaseYear,
    required this.duration,
    required this.director,
    required this.description,
    required this.genres,
    required this.languages,
    required this.cast,
    this.episodes = const [],
    this.isOriginal = false,
    this.top10Rank,
    this.watchProgress = 0.0,
    this.isDownloaded = false,
    this.downloadSize = '1.4 GB',
    required this.categories,
  });

  MovieModel copyWith({
    bool? isDownloaded,
    double? watchProgress,
  }) {
    return MovieModel(
      id: id,
      title: title,
      posterUrl: posterUrl,
      backdropUrl: backdropUrl,
      rating: rating,
      releaseYear: releaseYear,
      duration: duration,
      director: director,
      description: description,
      genres: genres,
      languages: languages,
      cast: cast,
      episodes: episodes,
      isOriginal: isOriginal,
      top10Rank: top10Rank,
      watchProgress: watchProgress ?? this.watchProgress,
      isDownloaded: isDownloaded ?? this.isDownloaded,
      downloadSize: downloadSize,
      categories: categories,
    );
  }
}
