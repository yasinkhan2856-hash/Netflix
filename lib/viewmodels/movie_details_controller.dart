import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../data/models/movie_details_args.dart';
import '../data/models/movie_model.dart';
import 'home_controller.dart';

class MovieDetailsController extends GetxController {
  late MovieModel movie;
  late String heroTag;

  final isDownloading = false.obs;
  final downloadProgress = 0.0.obs;
  final expandedDescription = false.obs;

  final relatedMovies = <MovieModel>[].obs;

  Timer? _downloadTimer;

  HomeController get _homeController => Get.find<HomeController>();

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as MovieDetailsArgs;
    movie = args.movie;
    heroTag = args.heroTag;

    relatedMovies.value = _homeController.allMovies
        .where((m) =>
            m.id != movie.id &&
            m.genres.any((g) => movie.genres.contains(g)))
        .take(10)
        .toList();
  }

  bool get isInWatchlist => _homeController.isInWatchlist(movie.id);

  void toggleWatchlist() {
    _homeController.toggleWatchlist(movie.id);
  }

  void startDownload() {
    if (movie.isDownloaded || isDownloading.value) {
      Get.snackbar(
        'Download',
        movie.isDownloaded
            ? 'Already downloaded'
            : 'Download already in progress',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xDD111111),
        colorText: Colors.white,
        margin: const EdgeInsets.only(bottom: 90),
        duration: const Duration(seconds: 2),
      );
      return;
    }
    isDownloading.value = true;
    downloadProgress.value = 0.0;
    _downloadTimer?.cancel();
    _downloadTimer = Timer.periodic(const Duration(milliseconds: 120), (t) {
      downloadProgress.value += 0.015;
      if (downloadProgress.value >= 1.0) {
        t.cancel();
        isDownloading.value = false;
        movie = movie.copyWith(isDownloaded: true);
        Get.snackbar(
          'Download',
          '${movie.title} downloaded successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xDD111111),
          colorText: Colors.white,
          margin: const EdgeInsets.only(bottom: 90),
          duration: const Duration(seconds: 2),
        );
      }
    });
  }

  @override
  void onClose() {
    _downloadTimer?.cancel();
    super.onClose();
  }
}
