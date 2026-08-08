import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../data/models/movie_model.dart';
import '../data/providers/mock_data_provider.dart';

class HomeController extends GetxController with GetSingleTickerProviderStateMixin {
  final featuredMovies = <MovieModel>[].obs;
  final allMovies = <MovieModel>[].obs;
  final watchlistMovieIds = <String>{'m1', 'm4'}.obs;

  final activeBannerIndex = 0.obs;
  late AnimationController zoomController;
  Timer? _bannerTimer;

  @override
  void onInit() {
    super.onInit();
    allMovies.value = MockDataProvider.movies;
    featuredMovies.value = MockDataProvider.movies
        .where((m) => m.categories.contains('Featured'))
        .toList();

    zoomController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat(reverse: true);

    _startBannerTimer();
  }

  void _startBannerTimer() {
    _bannerTimer = Timer.periodic(const Duration(seconds: 6), (timer) {
      if (featuredMovies.isNotEmpty) {
        activeBannerIndex.value = (activeBannerIndex.value + 1) % featuredMovies.length;
      }
    });
  }

  void toggleWatchlist(String movieId) {
    if (watchlistMovieIds.contains(movieId)) {
      watchlistMovieIds.remove(movieId);
      Get.snackbar(
        'Watchlist',
        'Removed from My List',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.black.withOpacity(0.85),
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } else {
      watchlistMovieIds.add(movieId);
      Get.snackbar(
        'Watchlist',
        'Added to My List',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.black.withOpacity(0.85),
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    }
  }

  bool isInWatchlist(String movieId) {
    return watchlistMovieIds.contains(movieId);
  }

  List<MovieModel> getByCategory(String category) {
    return allMovies.where((m) => m.categories.contains(category)).toList();
  }

  List<MovieModel> get continueWatching =>
      allMovies.where((m) => m.watchProgress > 0).toList();

  List<MovieModel> get top10Movies {
    final list = allMovies.where((m) => m.top10Rank != null).toList();
    list.sort((a, b) => (a.top10Rank ?? 99).compareTo(b.top10Rank ?? 99));
    return list;
  }

  @override
  void onClose() {
    _bannerTimer?.cancel();
    zoomController.dispose();
    super.onClose();
  }
}
