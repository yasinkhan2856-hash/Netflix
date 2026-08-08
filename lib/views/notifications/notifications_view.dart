import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../data/models/notification_model.dart';
import '../../viewmodels/notifications_controller.dart';
import '../shared/custom_network_image.dart';

class NotificationsView extends GetView<NotificationsController> {
  const NotificationsView({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(NotificationsController());

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: Obx(
                () => controller.notifications.isEmpty
                    ? _buildEmptyState()
                    : ListView.separated(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                        itemCount: controller.notifications.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) =>
                            _NotificationTile(
                              notification: controller.notifications[index],
                            ),
                      ),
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
            'Notifications',
            style: AppTypography.displayMedium.copyWith(fontSize: 22),
          ),
          const Spacer(),
          TextButton(
            onPressed: controller.markAllRead,
            child: Text(
              'Mark all read',
              style: AppTypography.titleMedium.copyWith(
                color: AppColors.primaryRed,
                fontSize: 13,
              ),
            ),
          ),
          IconButton(
            onPressed: controller.clearAll,
            icon: const Icon(Icons.delete_sweep_rounded,
                color: AppColors.textMuted, size: 22),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.notifications_off_rounded,
            color: AppColors.textMuted,
            size: 60,
          ),
          const SizedBox(height: 14),
          Text(
            'No notifications',
            style: AppTypography.titleMedium.copyWith(
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'New releases and recommendations will appear here',
            textAlign: TextAlign.center,
            style: AppTypography.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final NotificationModel notification;

  const _NotificationTile({required this.notification});

  IconData get _typeIcon {
    switch (notification.type) {
      case 'new_release':
        return Icons.new_releases_rounded;
      case 'trending':
        return Icons.local_fire_department_rounded;
      default:
        return Icons.thumb_up_alt_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<NotificationsController>();

    return GestureDetector(
      onTap: () => controller.markRead(notification.id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: notification.isRead
              ? Colors.white.withOpacity(0.03)
              : AppColors.primaryRed.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: notification.isRead
                ? Colors.white10
                : AppColors.primaryRed.withOpacity(0.35),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Type Icon in red circle
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.primaryGradient,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryRed.withOpacity(0.35),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Icon(_typeIcon, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CustomNetworkImage(
                imageUrl: notification.thumbnailUrl,
                width: 64,
                height: 64,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: AppTypography.titleMedium.copyWith(
                            fontSize: 14,
                            fontWeight: notification.isRead
                                ? FontWeight.w600
                                : FontWeight.w800,
                          ),
                        ),
                      ),
                      // Unread dot
                      AnimatedOpacity(
                        opacity: notification.isRead ? 0.0 : 1.0,
                        duration: const Duration(milliseconds: 300),
                        child: Container(
                          width: 9,
                          height: 9,
                          decoration: const BoxDecoration(
                            color: AppColors.primaryRed,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    notification.description,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 12,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        _typeIcon,
                        color: AppColors.textMuted,
                        size: 13,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        notification.timestamp,
                        style: AppTypography.labelSmall.copyWith(
                          fontSize: 10,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
