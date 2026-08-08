import 'dart:async';

import 'package:get/get.dart';

import '../data/models/movie_model.dart';
import '../data/providers/mock_data_provider.dart';
import 'home_controller.dart';

class SearchController extends GetxController {
  final searchQuery = ''.obs;
  final isVoiceActive = false.obs;
  final voiceText = ''.obs;

  final trendingSearches = <String>[
    'Cyberpunk 2099',
    'Stranger Chronicles',
    'Interstellar',
    'Haunted Manor',
    'Anime Odyssey',
    'Galactic Horizon',
  ].obs;

  final popularActors = MockDataProvider.sampleActors;

  final categories = [
    'Action',
    'Comedy',
    'Drama',
    'Sci-Fi',
    'Horror',
    'Animation',
    'Romance',
    'Thriller',
  ];

  final recommended = <MovieModel>[].obs;

  Timer? _voiceTimer;

  List<MovieModel> get allMovies =>
      Get.find<HomeController>().allMovies;

  List<MovieModel> get results {
    final q = searchQuery.value.trim().toLowerCase();
    if (q.isEmpty) return const [];
    return allMovies.where((m) {
      final text = '${m.title} ${m.genres.join(' ')} ${m.director}'
          .toLowerCase();
      return text.contains(q);
    }).toList();
  }

  @override
  void onInit() {
    super.onInit();
    final shuffled = List<MovieModel>.from(allMovies)..shuffle();
    recommended.value = shuffled.take(9).toList();
  }

  void updateQuery(String query) {
    searchQuery.value = query;
  }

  void clearQuery() {
    searchQuery.value = '';
  }

  void searchCategory(String category) {
    searchQuery.value = category;
  }

  void startVoiceSearch() {
    if (isVoiceActive.value) return;
    isVoiceActive.value = true;
    voiceText.value = 'Listening...';

    _voiceTimer?.cancel();
    _voiceTimer = Timer(const Duration(seconds: 2), () {
      voiceText.value = 'cyberpunk 2099';
    });
    _voiceTimer = Timer(const Duration(milliseconds: 2800), () {
      isVoiceActive.value = false;
      searchQuery.value = 'cyberpunk';
    });
  }

  void cancelVoiceSearch() {
    _voiceTimer?.cancel();
    isVoiceActive.value = false;
  }

  @override
  void onClose() {
    _voiceTimer?.cancel();
    super.onClose();
  }
}
