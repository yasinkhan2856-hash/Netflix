class EpisodeModel {
  final int episodeNumber;
  final String title;
  final String duration;
  final String overview;
  final String thumbnailUrl;

  const EpisodeModel({
    required this.episodeNumber,
    required this.title,
    required this.duration,
    required this.overview,
    required this.thumbnailUrl,
  });
}
