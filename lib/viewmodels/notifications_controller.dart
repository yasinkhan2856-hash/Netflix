import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../data/models/notification_model.dart';
import '../data/providers/mock_data_provider.dart';
import 'main_navigation_controller.dart';

class NotificationsController extends GetxController {
  final notifications = <NotificationModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    notifications.value = MockDataProvider.notifications;
  }

  void markRead(String id) {
    final index = notifications.indexWhere((n) => n.id == id);
    if (index != -1 && !notifications[index].isRead) {
      notifications[index] = notifications[index].copyWith(isRead: true);
    }
  }

  void markAllRead() {
    notifications.value = notifications
        .map((n) => n.copyWith(isRead: true))
        .toList();
    Get.find<MainNavigationController>().clearNotifications();
    Get.snackbar(
      'Notifications',
      'All marked as read',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xDD111111),
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );
  }

  void clearAll() {
    notifications.clear();
    Get.find<MainNavigationController>().clearNotifications();
    Get.snackbar(
      'Notifications',
      'All notifications cleared',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xDD111111),
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );
  }
}
