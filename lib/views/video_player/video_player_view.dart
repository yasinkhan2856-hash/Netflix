import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../data/models/episode_model.dart';
import '../../viewmodels/video_player_controller.dart';
import '../shared/custom_network_image.dart';
import '../shared/glass_container.dart';

class VideoPlayerView extends GetView<VideoPlayerController> {
  const VideoPlayerView({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(VideoPlayerController());

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Thumbnail background
          CustomNetworkImage(
            imageUrl: controller.movie.backdropUrl,
            fit: BoxFit.cover,
          ),
          // Cinematic dark overlay
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.black.withOpacity(0.85),
                  Colors.black.withOpacity(0.25),
                  Colors.black.withOpacity(0.85),
                ],
                stops: const [0.0, 0.35, 1.0],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          // Gesture layer
          _buildGestureLayer(context),

          // Buffering spinner
          Obx(
            () => controller.isBuffering.value
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryRed,
                      strokeWidth: 3,
                    ),
                  )
                : const SizedBox.shrink(),
          ),

          // Controls
          Obx(
            () => AnimatedOpacity(
              opacity: controller.showControls.value ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 250),
              child: IgnorePointer(
                ignoring: !controller.showControls.value,
                child: _buildControls(),
              ),
            ),
          ),

          // Brightness overlay (left)
          Obx(
            () => Positioned(
              left: 24,
              top: MediaQuery.of(context).size.height * 0.4,
              child: AnimatedOpacity(
                opacity: controller.showBrightnessOverlay.value ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 200),
                child: _VerticalGestureOverlay(
                  icon: Icons.brightness_6_rounded,
                  label: 'Brightness',
                  value: controller.brightness.value,
                ),
              ),
            ),
          ),

          // Volume overlay (right)
          Obx(
            () => Positioned(
              right: 24,
              top: MediaQuery.of(context).size.height * 0.4,
              child: AnimatedOpacity(
                opacity: controller.showVolumeOverlay.value ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 200),
                child: _VerticalGestureOverlay(
                  icon: Icons.volume_up_rounded,
                  label: 'Volume',
                  value: controller.volume.value,
                ),
              ),
            ),
          ),

          // Seek feedback popup
          Obx(
            () => controller.showSeekFeedback.value
                ? _SeekFeedback(seconds: controller.seekFeedback.value)
                : const SizedBox.shrink(),
          ),

          // Next Episode Card
          Obx(
            () => controller.position.value.inSeconds >
                    (controller.totalDuration.inSeconds * 0.82) &&
                    controller.hasEpisodes
                ? _NextEpisodeCard(
                    episode: controller.episodes[
                        (controller.activeEpisodeIndex.value + 1) %
                            controller.episodes.length],
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  // ─── Gesture Layer (Tap / Double-Tap / Vertical Drags) ──────────────────
  Widget _buildGestureLayer(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: controller.toggleControls,
      onDoubleTapDown: (details) {
        final isLeft = details.localPosition.dx < width / 2;
        controller.seekBy(isLeft ? -10 : 10);
      },
      onVerticalDragUpdate: (details) {
        final delta = details.primaryDelta ?? 0;
        if (details.localPosition.dx < width / 2) {
          controller.adjustBrightness(-delta / 300);
        } else {
          controller.adjustVolume(-delta / 300);
        }
      },
      child: const SizedBox.expand(),
    );
  }

  // ─── Controls ───────────────────────────────────────────────────────────
  Widget _buildControls() {
    return SafeArea(
      child: Column(
        children: [
          _buildTopBar(),
          const Spacer(),
          _buildCenterPlayButton(),
          const Spacer(),
          _buildSeekBar(),
          _buildControlsRow(),
          const SizedBox(height: 14),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Get.back(),
            icon: const Icon(Icons.arrow_back_ios_new_rounded,
                color: Colors.white, size: 22),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  controller.movie.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.titleMedium.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Obx(
                  () => controller.hasEpisodes
                      ? Text(
                          'S1:E${controller.activeEpisodeIndex.value + 1} • ${controller.episodes[controller.activeEpisodeIndex.value].title}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelSmall.copyWith(
                            color: Colors.white70,
                            fontSize: 11,
                          ),
                        )
                      : Text(
                          'Now Playing • ${controller.currentQuality.value}',
                          style: AppTypography.labelSmall.copyWith(
                            color: Colors.white70,
                            fontSize: 11,
                          ),
                        ),
                ),
              ],
            ),
          ),
          // Picture-in-Picture
          IconButton(
            onPressed: () {
              Get.snackbar(
                'Picture-in-Picture',
                'Mini player mode',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.black87,
                colorText: Colors.white,
                margin: const EdgeInsets.only(bottom: 100),
                duration: const Duration(seconds: 1),
              );
            },
            icon: const Icon(Icons.picture_in_picture_alt_rounded,
                color: Colors.white, size: 22),
          ),
          const SizedBox(width: 4),
          IconButton(
            onPressed: controller.simulateBuffering,
            icon: const Icon(Icons.cast_rounded, color: Colors.white, size: 22),
          ),
        ],
      ),
    );
  }

  Widget _buildCenterPlayButton() {
    return Obx(
      () => GestureDetector(
        onTap: controller.togglePlay,
        child: AnimatedScale(
          scale: controller.isPlaying.value ? 1.0 : 1.15,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutBack,
          child: Container(
            width: 74,
            height: 74,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.black.withOpacity(0.45),
              border: Border.all(color: Colors.white30, width: 1.5),
              boxShadow: controller.isPlaying.value
                  ? []
                  : [
                      BoxShadow(
                        color: AppColors.primaryRed.withOpacity(0.5),
                        blurRadius: 24,
                        spreadRadius: 3,
                      ),
                    ],
            ),
            child: Icon(
              controller.isPlaying.value
                  ? Icons.play_arrow_rounded
                  : Icons.pause_rounded,
              color: Colors.white,
              size: 46,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSeekBar() {
    return Obx(
      () => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            SliderTheme(
              data: SliderTheme.of(Get.context!).copyWith(
                activeTrackColor: AppColors.primaryRed,
                inactiveTrackColor: Colors.white24,
                trackHeight: 3.5,
                thumbColor: Colors.white,
                thumbShape: const RoundSliderThumbShape(
                  enabledThumbRadius: 6,
                ),
                overlayShape:
                    const RoundSliderOverlayShape(overlayRadius: 14),
                overlayColor: AppColors.primaryRed.withOpacity(0.3),
              ),
              child: Slider(
                value: controller.position.value.inSeconds
                    .toDouble()
                    .clamp(0.0, controller.totalDuration.inSeconds.toDouble()),
                max: controller.totalDuration.inSeconds.toDouble(),
                onChanged: (value) =>
                    controller.seekToFraction(value / controller.totalDuration.inSeconds),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    controller.formatDuration(controller.position.value),
                    style: AppTypography.labelSmall.copyWith(
                      color: Colors.white,
                      fontSize: 11,
                      fontFeatures: const [],
                    ),
                  ),
                  Text(
                    controller.formatDuration(controller.totalDuration),
                    style: AppTypography.labelSmall.copyWith(
                      color: Colors.white70,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlsRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _ControlButton(
            icon: Icons.speed_rounded,
            label: Obx(
              () => Text(
                '${controller.playbackSpeed.value}x',
                style: _chipStyle,
              ),
            ),
            onTap: controller.cycleSpeed,
          ),
          _ControlButton(
            icon: Icons.subtitles_rounded,
            label: Obx(
              () => Text(
                controller.currentSubtitle.value == 'Off'
                    ? 'Subtitles'
                    : 'Subtitle',
                style: _chipStyle,
              ),
            ),
            onTap: controller.changeSubtitle,
          ),
          _ControlButton(
            icon: Icons.language_rounded,
            label: Obx(
              () => Text(
                controller.currentAudio.value,
                style: _chipStyle,
              ),
            ),
            onTap: controller.changeAudio,
          ),
          _ControlButton(
            icon: Icons.high_quality_rounded,
            label: Obx(
              () => Text(
                controller.currentQuality.value,
                style: _chipStyle,
              ),
            ),
            onTap: controller.cycleQuality,
          ),
          _ControlButton(
            icon: Icons.playlist_play_rounded,
            label: Text(
              controller.hasEpisodes ? 'Episodes' : 'More',
              style: _chipStyle,
            ),
            onTap: controller.hasEpisodes ? _openEpisodeSheet : null,
          ),
        ],
      ),
    );
  }

  TextStyle get _chipStyle => AppTypography.labelSmall.copyWith(
        color: Colors.white,
        fontSize: 10,
        fontWeight: FontWeight.w600,
      );

  void _openEpisodeSheet() {
    controller.showControls.value = false;
    Get.bottomSheet(
      _EpisodeSheet(controller: controller),
      isScrollControlled: true,
      backgroundColor: const Color(0xF0141414),
      barrierColor: Colors.black.withOpacity(0.6),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    );
  }
}

// ─── Control Button ───────────────────────────────────────────────────────
class _ControlButton extends StatelessWidget {
  final IconData icon;
  final Widget label;
  final VoidCallback? onTap;

  const _ControlButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 22),
          const SizedBox(height: 4),
          label,
        ],
      ),
    );
  }
}

// ─── Vertical Gesture Overlay (Brightness / Volume) ───────────────────────
class _VerticalGestureOverlay extends StatelessWidget {
  final IconData icon;
  final String label;
  final double value;

  const _VerticalGestureOverlay({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      opacity: 0.35,
      blur: 12,
      borderRadius: BorderRadius.circular(14),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 26),
          const SizedBox(height: 10),
          SizedBox(
            height: 120,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 5,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                Align(
                  alignment: Alignment(0, 1 - (value * 2 - 1)),
                  child: Container(
                    width: 5,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.primaryRed,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              color: Colors.white,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Seek Feedback Popup ──────────────────────────────────────────────────
class _SeekFeedback extends StatelessWidget {
  final int seconds;

  const _SeekFeedback({required this.seconds});

  @override
  Widget build(BuildContext context) {
    final forward = seconds > 0;
    return Center(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.8, end: 1.0),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutBack,
        builder: (context, value, child) => Transform.scale(
          scale: value,
          child: GlassContainer(
            opacity: 0.4,
            blur: 14,
            borderRadius: BorderRadius.circular(16),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  forward
                      ? Icons.fast_forward_rounded
                      : Icons.fast_rewind_rounded,
                  color: Colors.white,
                  size: 26,
                ),
                const SizedBox(width: 8),
                Text(
                  '${forward ? '+' : ''}$seconds s',
                  style: AppTypography.titleLarge.copyWith(
                    color: Colors.white,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Next Episode Card ────────────────────────────────────────────────────
class _NextEpisodeCard extends StatelessWidget {
  final EpisodeModel episode;

  const _NextEpisodeCard({required this.episode});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: 16,
      bottom: 120,
      child: GestureDetector(
        onTap: () => Get.find<VideoPlayerController>()
            .changeEpisode(episode.episodeNumber - 1),
        child: GlassContainer(
          opacity: 0.4,
          blur: 18,
          borderRadius: BorderRadius.circular(14),
          padding: const EdgeInsets.all(10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CustomNetworkImage(
                  imageUrl: episode.thumbnailUrl,
                  width: 96,
                  height: 58,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'UP NEXT',
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.primaryRed,
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    episode.title,
                    style: AppTypography.bodyMedium.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Episode ${episode.episodeNumber}',
                    style: AppTypography.labelSmall.copyWith(fontSize: 10),
                  ),
                ],
              ),
              const SizedBox(width: 8),
              const Icon(Icons.play_circle_fill_rounded,
                  color: AppColors.primaryRed, size: 30),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Episode Bottom Sheet ─────────────────────────────────────────────────
class _EpisodeSheet extends StatelessWidget {
  final VideoPlayerController controller;

  const _EpisodeSheet({required this.controller});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.white38,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Episodes',
              style: AppTypography.titleLarge,
            ),
            const SizedBox(height: 12),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.55,
              ),
              child: Obx(
                () => ListView.separated(
                  shrinkWrap: true,
                  itemCount: controller.episodes.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final episode = controller.episodes[index];
                    final isActive =
                        controller.activeEpisodeIndex.value == index;
                    return GestureDetector(
                      onTap: () {
                        controller.changeEpisode(index);
                        Get.back();
                      },
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isActive
                              ? AppColors.primaryRed.withOpacity(0.15)
                              : Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isActive
                                ? AppColors.primaryRed.withOpacity(0.6)
                                : Colors.white10,
                          ),
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: CustomNetworkImage(
                                imageUrl: episode.thumbnailUrl,
                                width: 110,
                                height: 64,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    episode.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.bodyMedium.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${episode.duration} • Ep ${episode.episodeNumber}',
                                    style: AppTypography.labelSmall
                                        .copyWith(fontSize: 10),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              isActive
                                  ? Icons.graphic_eq_rounded
                                  : Icons.play_circle_outline_rounded,
                              color: isActive
                                  ? AppColors.primaryRed
                                  : Colors.white38,
                              size: 26,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
