import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';

class SettingsController extends GetxController {
  final defaultQuality = 'Auto (4K)'.obs;
  final audioLanguage = 'English'.obs;
  final subtitleLanguage = 'English'.obs;
  final appLanguage = 'English (US)'.obs;
  final themeMode = 'MovieBox Dark'.obs;

  final autoPlayNext = true.obs;
  final wifiOnlyDownloads = true.obs;
  final allowNotifications = true.obs;
  final notifyNewReleases = true.obs;
  final notifyTrending = true.obs;
  final notifyRecommendations = true.obs;
  final privacyAds = false.obs;
  final privacyDataCollection = true.obs;

  void pickOption(String current, List<String> options, String title) {
    Get.bottomSheet(
      _PickerSheet(
        title: title,
        options: options,
        current: current,
        onSelected: (value) => _applyOption(title, value),
      ),
      backgroundColor: const Color(0xF0141414),
      barrierColor: Colors.black.withOpacity(0.7),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    );
  }

  void _applyOption(String title, String value) {
    switch (title) {
      case 'Video Quality':
        defaultQuality.value = value;
        break;
      case 'Audio Language':
        audioLanguage.value = value;
        break;
      case 'Subtitle Language':
        subtitleLanguage.value = value;
        break;
      case 'Language':
        appLanguage.value = value;
        break;
      case 'Theme':
        themeMode.value = value;
        break;
    }
  }
}

class SettingsView extends GetView<SettingsController> {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(SettingsController());

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 30),
                children: [
                  _buildPlaybackSection(),
                  _buildAudioSection(),
                  _buildAppSection(),
                  _buildNotificationsSection(),
                  _buildPrivacySection(),
                  _buildAboutSection(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 10, 8, 10),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Get.back(),
            icon: const Icon(Icons.arrow_back_ios_new_rounded,
                color: Colors.white, size: 22),
          ),
          Text(
            'Settings',
            style: AppTypography.displayMedium.copyWith(fontSize: 22),
          ),
        ],
      ),
    );
  }

  // ─── Playback ───────────────────────────────────────────────────────────
  Widget _buildPlaybackSection() {
    return _SettingsSection(
      title: 'Playback',
      children: [
        Obx(
          () => _SettingsTile(
            icon: Icons.high_quality_rounded,
            title: 'Default Video Quality',
            subtitle: controller.defaultQuality.value,
            onTap: () => controller.pickOption(
              controller.defaultQuality.value,
              ['Auto (4K)', '4K HDR', '1080p', '720p', '480p'],
              'Video Quality',
            ),
          ),
        ),
        Obx(
          () => _SwitchTile(
            icon: Icons.skip_next_rounded,
            title: 'Auto-Play Next Episode',
            subtitle: 'Continue playing the next episode automatically',
            value: controller.autoPlayNext.value,
            onChanged: (v) => controller.autoPlayNext.value = v,
          ),
        ),
        Obx(
          () => _SwitchTile(
            icon: Icons.wifi_rounded,
            title: 'Wi-Fi Only Downloads',
            subtitle: 'Only download over Wi-Fi to save data',
            value: controller.wifiOnlyDownloads.value,
            onChanged: (v) => controller.wifiOnlyDownloads.value = v,
          ),
        ),
      ],
    );
  }

  // ─── Audio & Subtitles ──────────────────────────────────────────────────
  Widget _buildAudioSection() {
    return _SettingsSection(
      title: 'Audio & Subtitles',
      children: [
        Obx(
          () => _SettingsTile(
            icon: Icons.language_rounded,
            title: 'Audio Language',
            subtitle: controller.audioLanguage.value,
            onTap: () => controller.pickOption(
              controller.audioLanguage.value,
              ['English', 'Spanish', 'French', 'Japanese', 'German'],
              'Audio Language',
            ),
          ),
        ),
        Obx(
          () => _SettingsTile(
            icon: Icons.subtitles_rounded,
            title: 'Subtitle Language',
            subtitle: controller.subtitleLanguage.value,
            onTap: () => controller.pickOption(
              controller.subtitleLanguage.value,
              ['English', 'Spanish', 'French', 'Japanese', 'German'],
              'Subtitle Language',
            ),
          ),
        ),
      ],
    );
  }

  // ─── App ────────────────────────────────────────────────────────────────
  Widget _buildAppSection() {
    return _SettingsSection(
      title: 'App',
      children: [
        Obx(
          () => _SettingsTile(
            icon: Icons.palette_rounded,
            title: 'Theme',
            subtitle: controller.themeMode.value,
            onTap: () => controller.pickOption(
              controller.themeMode.value,
              ['MovieBox Dark', 'Midnight Red'],
              'Theme',
            ),
          ),
        ),
        Obx(
          () => _SettingsTile(
            icon: Icons.translate_rounded,
            title: 'Language',
            subtitle: controller.appLanguage.value,
            onTap: () => controller.pickOption(
              controller.appLanguage.value,
              ['English (US)', 'Español', 'Français', '日本語'],
              'Language',
            ),
          ),
        ),
        Obx(
          () => _SwitchTile(
            icon: Icons.notifications_active_rounded,
            title: 'Push Notifications',
            subtitle: 'Get notified about new releases and trending titles',
            value: controller.allowNotifications.value,
            onChanged: (v) => controller.allowNotifications.value = v,
          ),
        ),
      ],
    );
  }

  // ─── Notification Preferences ───────────────────────────────────────────
  Widget _buildNotificationsSection() {
    return _SettingsSection(
      title: 'Notification Preferences',
      children: [
        Obx(
          () => _SwitchTile(
            icon: Icons.new_releases_rounded,
            title: 'New Releases',
            subtitle: 'Alerts for movies and shows added to MovieBox',
            value: controller.notifyNewReleases.value,
            onChanged: (v) => controller.notifyNewReleases.value = v,
          ),
        ),
        Obx(
          () => _SwitchTile(
            icon: Icons.local_fire_department_rounded,
            title: 'Trending',
            subtitle: 'Daily top 10 and trending updates',
            value: controller.notifyTrending.value,
            onChanged: (v) => controller.notifyTrending.value = v,
          ),
        ),
        Obx(
          () => _SwitchTile(
            icon: Icons.thumb_up_alt_rounded,
            title: 'Recommendations',
            subtitle: 'Personalized picks based on your history',
            value: controller.notifyRecommendations.value,
            onChanged: (v) => controller.notifyRecommendations.value = v,
          ),
        ),
      ],
    );
  }

  // ─── Privacy ────────────────────────────────────────────────────────────
  Widget _buildPrivacySection() {
    return _SettingsSection(
      title: 'Privacy',
      children: [
        Obx(
          () => _SwitchTile(
            icon: Icons.ads_click_rounded,
            title: 'Personalized Ads',
            subtitle: 'Allow ads based on your watch history',
            value: controller.privacyAds.value,
            onChanged: (v) => controller.privacyAds.value = v,
          ),
        ),
        Obx(
          () => _SwitchTile(
            icon: Icons.privacy_tip_rounded,
            title: 'Usage Data Collection',
            subtitle: 'Help improve MovieBox with anonymous data',
            value: controller.privacyDataCollection.value,
            onChanged: (v) => controller.privacyDataCollection.value = v,
          ),
        ),
      ],
    );
  }

  // ─── About ──────────────────────────────────────────────────────────────
  Widget _buildAboutSection() {
    return _SettingsSection(
      title: 'About',
      children: [
        _SettingsTile(
          icon: Icons.info_outline_rounded,
          title: 'About MovieBox',
          subtitle: 'Version 1.0.0 (Build 8)',
          onTap: () {
            Get.dialog(
              AlertDialog(
                backgroundColor: AppColors.surfaceDark,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                title: Text(
                  'MovieBox',
                  style: AppTypography.titleLarge,
                ),
                content: Text(
                  'Premium cinematic streaming concept UI built with Flutter, '
                  'GetX and MVVM architecture.\n\n© 2026 MovieBox Studio',
                  style: AppTypography.bodyMedium,
                ),
                actions: [
                  TextButton(
                    onPressed: () => Get.back(),
                    child: Text(
                      'Close',
                      style: AppTypography.titleMedium.copyWith(
                        color: AppColors.primaryRed,
                      ),
                    ),
                  ),
                ],
              ),
              barrierDismissible: true,
            );
          },
        ),
        _SettingsTile(
          icon: Icons.star_border_rounded,
          title: 'Rate MovieBox',
          subtitle: 'Share your experience',
          onTap: () {
            Get.snackbar(
              'MovieBox',
              'Thanks for the love! (demo)',
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: const Color(0xDD111111),
              colorText: Colors.white,
              duration: const Duration(seconds: 2),
            );
          },
        ),
      ],
    );
  }
}

// ─── Section Container ────────────────────────────────────────────────────
class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SettingsSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 18, 4, 10),
          child: Text(
            title.toUpperCase(),
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.04),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white10),
          ),
          child: Column(
            children: List.generate(children.length, (index) {
              return Column(
                children: [
                  if (index > 0)
                    const Divider(
                      height: 1,
                      indent: 56,
                      color: Colors.white10,
                    ),
                  children[index],
                ],
              );
            }),
          ),
        ),
      ],
    );
  }
}

// ─── Settings Tile ────────────────────────────────────────────────────────
class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.primaryRed.withOpacity(0.12),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
      title: Text(
        title,
        style: AppTypography.bodyMedium.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: AppTypography.labelSmall.copyWith(fontSize: 11),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppColors.textMuted,
        size: 22,
      ),
    );
  }
}

// ─── Switch Tile ──────────────────────────────────────────────────────────
class _SwitchTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.primaryRed.withOpacity(0.12),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
      title: Text(
        title,
        style: AppTypography.bodyMedium.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: AppTypography.labelSmall.copyWith(fontSize: 11),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeTrackColor: AppColors.primaryRed.withOpacity(0.7),
        activeColor: Colors.white,
        inactiveTrackColor: Colors.white24,
        inactiveThumbColor: Colors.white54,
      ),
    );
  }
}

// ─── Picker Bottom Sheet ──────────────────────────────────────────────────
class _PickerSheet extends StatelessWidget {
  final String title;
  final List<String> options;
  final String current;
  final ValueChanged<String> onSelected;

  const _PickerSheet({
    required this.title,
    required this.options,
    required this.current,
    required this.onSelected,
  });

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
              title,
              style: AppTypography.titleLarge,
            ),
            const SizedBox(height: 10),
            ...options.map(
              (option) => GestureDetector(
                onTap: () {
                  onSelected(option);
                  Get.back();
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          option,
                          style: AppTypography.bodyLarge.copyWith(
                            color: option == current
                                ? Colors.white
                                : AppColors.textSecondary,
                            fontWeight: option == current
                                ? FontWeight.w700
                                : FontWeight.w400,
                          ),
                        ),
                      ),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: option == current
                                ? AppColors.primaryRed
                                : Colors.white24,
                            width: 2,
                          ),
                          color: option == current
                              ? AppColors.primaryRed
                              : Colors.transparent,
                        ),
                        child: option == current
                            ? const Icon(
                                Icons.check_rounded,
                                color: Colors.white,
                                size: 14,
                              )
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
