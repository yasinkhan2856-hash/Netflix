import 'package:get/get.dart';

class MainNavigationController extends GetxController {
  final currentIndex = 0.obs;
  final unreadNotifications = 3.obs;

  void changePage(int index) {
    currentIndex.value = index;
  }

  void clearNotifications() {
    unreadNotifications.value = 0;
  }
}
