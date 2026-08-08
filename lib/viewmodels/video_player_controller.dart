import 'dart:async';

import 'package:get/get.dart';

import '../data/models/episode_model.dart';
import '../data/models/movie_details_args.dart';
import '../data/models/movie_model.dart';

class VideoPlayerController extends GetxController
    with GetSingleTickerProviderStateMixin {
  late MovieModel movie;

  final isPlaying = true.obs;
  final showControls = true.obs;
  final isBuffering = false.obs;
  final playbackSpeed = 1.0.obs;
  final volume = 0.8.obs;
  final brightness = 0.7.obs;
  final activeEpisodeIndex = 0.obs;
  final currentAudio = 'English'.obs;
  final currentSubtitle = 'Off'.obs;
  final currentQuality = '4K HDR'.obs;

  final position = Duration.zero.obs;
  late Duration totalDuration;

  // Gesture feedback overlays
  final gestureLabel = ''.obs;
  final showBrightnessOverlay = false.obs;
  final showVolumeOverlay = false.obs;
  final seekFeedback = 0.obs; // seconds, animated popup
  final showSeekFeedback = false.obs;

  Timer? _playbackTimer;
  Timer? _controlsTimer;
  Timer? _bufferingTimer;

  List<EpisodeModel> get episodes => movie.episodes;

  bool get hasEpisodes => movie.episodes.isNotEmpty;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is MovieDetailsArgs) {
      movie = args.movie;
    } else {
      movie = args as MovieModel;
    }
    totalDuration = Duration(
      minutes: hasEpisodes ? 52 : 45,
    );
    position.value = Duration(minutes: hasEpisodes ? 12 : 9);
    _startPlayback();
    _scheduleControlsHide();
  }

  void _startPlayback() {
    _playbackTimer?.cancel();
    _playbackTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!isPlaying.value) return;
      position.value += const Duration(seconds: 1);
      if (position.value >= totalDuration) {
        _playbackTimer?.cancel();
        isPlaying.value = false;
      }
    });
  }

  void togglePlay() {
    isPlaying.value = !isPlaying.value;
    _scheduleControlsHide();
    if (isPlaying.value) {
      _startPlayback();
    }
  }

  void toggleControls() {
    showControls.value = !showControls.value;
    if (showControls.value) _scheduleControlsHide();
  }

  void _scheduleControlsHide() {
    _controlsTimer?.cancel();
    _controlsTimer = Timer(const Duration(seconds: 3), () {
      if (isPlaying.value) showControls.value = false;
    });
  }

  void seekBy(int seconds) {
    seekFeedback.value = seconds;
    showSeekFeedback.value = true;
    Future.delayed(const Duration(milliseconds: 900), () {
      showSeekFeedback.value = false;
    });
    position.value += Duration(seconds: seconds);
    if (position.value < Duration.zero) position.value = Duration.zero;
    if (position.value > totalDuration) {
      position.value = totalDuration;
    }
    _scheduleControlsHide();
  }

  void seekToFraction(double fraction) {
    position.value = Duration(
      seconds: (totalDuration.inSeconds * fraction).round(),
    );
    _scheduleControlsHide();
  }

  void cycleSpeed() {
    const speeds = [1.0, 1.25, 1.5, 2.0];
    final index = speeds.indexOf(playbackSpeed.value);
    playbackSpeed.value = speeds[(index + 1) % speeds.length];
    gestureLabel.value = '${playbackSpeed.value}x';
    _showGestureFeedback(400);
  }

  void changeAudio() {
    final options = ['English', 'Spanish', 'French', 'Japanese'];
    final index = options.indexOf(currentAudio.value);
    currentAudio.value = options[(index + 1) % options.length];
    gestureLabel.value = 'Audio: ${currentAudio.value}';
    _showGestureFeedback(400);
  }

  void changeSubtitle() {
    final options = ['Off', 'English', 'Spanish', 'French'];
    final index = options.indexOf(currentSubtitle.value);
    currentSubtitle.value = options[(index + 1) % options.length];
    gestureLabel.value = 'Subtitles: ${currentSubtitle.value}';
    _showGestureFeedback(400);
  }

  void cycleQuality() {
    const options = ['4K HDR', '1080p', '720p', '480p'];
    final index = options.indexOf(currentQuality.value);
    currentQuality.value = options[(index + 1) % options.length];
    gestureLabel.value = 'Quality: ${currentQuality.value}';
    _showGestureFeedback(400);
  }

  void changeEpisode(int index) {
    activeEpisodeIndex.value = index;
    position.value = Duration.zero;
    isPlaying.value = true;
    _startPlayback();
    _scheduleControlsHide();
  }

  void adjustBrightness(double delta) {
    brightness.value = (brightness.value + delta).clamp(0.1, 1.0);
    showBrightnessOverlay.value = true;
    Future.delayed(const Duration(milliseconds: 600), () {
      showBrightnessOverlay.value = false;
    });
  }

  void adjustVolume(double delta) {
    volume.value = (volume.value + delta).clamp(0.0, 1.0);
    showVolumeOverlay.value = true;
    Future.delayed(const Duration(milliseconds: 600), () {
      showVolumeOverlay.value = false;
    });
  }

  void simulateBuffering() {
    _bufferingTimer?.cancel();
    isBuffering.value = true;
    _bufferingTimer = Timer(const Duration(milliseconds: 1500), () {
      isBuffering.value = false;
    });
  }

  void _showGestureFeedback(int ms) {
    showControls.value = true;
    Future.delayed(Duration(milliseconds: ms), () {
      if (isPlaying.value) _scheduleControlsHide();
    });
  }

  String formatDuration(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '${d.inHours > 0 ? '${d.inHours}:' : ''}$minutes:$seconds';
  }

  @override
  void onClose() {
    _playbackTimer?.cancel();
    _controlsTimer?.cancel();
    _bufferingTimer?.cancel();
    super.onClose();
  }
}
