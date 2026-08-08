import 'dart:async';

import 'package:get/get.dart';

import '../data/models/movie_model.dart';
import 'home_controller.dart';

class DownloadsController extends GetxController {
  final downloadingIds = <String>{}.obs;
  final progress = <String, double>{}.obs;
  final completedIds = <String>{}.obs;

  final Map<String, Timer> _timers = {};

  List<MovieModel> get allMovies => Get.find<HomeController>().allMovies;

  List<MovieModel> get downloadedMovies => allMovies
      .where((m) =>
          m.isDownloaded ||
          completedIds.contains(m.id) ||
          downloadingIds.contains(m.id))
      .toList();

  List<MovieModel> get inProgressMovies => allMovies
      .where((m) => downloadingIds.contains(m.id))
      .toList();

  double progressOf(MovieModel movie) => progress[movie.id] ?? 0.0;

  bool isDownloaded(MovieModel movie) =>
      movie.isDownloaded || completedIds.contains(movie.id);

  void startDownload(MovieModel movie) {
    if (isDownloaded(movie) || downloadingIds.contains(movie.id)) return;

    downloadingIds.add(movie.id);
    progress[movie.id] = 0.0;

    _timers[movie.id] = Timer.periodic(
      const Duration(milliseconds: 200),
      (timer) {
        final current = progress[movie.id] ?? 0.0;
        final next = current + 0.02;
        progress[movie.id] = next;
        if (next >= 1.0) {
          timer.cancel();
          _timers.remove(movie.id);
          downloadingIds.remove(movie.id);
          completedIds.add(movie.id);
        }
      },
    );
  }

  void removeDownload(MovieModel movie) {
    completedIds.remove(movie.id);
    _timers[movie.id]?.cancel();
    _timers.remove(movie.id);
    downloadingIds.remove(movie.id);
    progress.remove(movie.id);
  }

  @override
  void onClose() {
    for (final timer in _timers.values) {
      timer.cancel();
    }
    super.onClose();
  }
}
