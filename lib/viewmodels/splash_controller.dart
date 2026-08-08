import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../app/routes/app_routes.dart';
import '../../views/splash/widgets/glowing_particles_painter.dart';

class SplashController extends GetxController with GetSingleTickerProviderStateMixin {
  late AnimationController animationController;
  late Animation<double> scaleAnimation;
  late Animation<double> logoFadeAnimation;

  final isMuted = false.obs;
  final particles = <Particle>[].obs;

  @override
  void onInit() {
    super.onInit();
    _generateParticles();

    animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3500),
    );

    scaleAnimation = Tween<double>(begin: 1.0, end: 1.25).animate(
      CurvedAnimation(
        parent: animationController,
        curve: Curves.easeInOutCubic,
      ),
    );

    logoFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: animationController,
        curve: const Interval(0.2, 0.7, curve: Curves.easeIn),
      ),
    );

    animationController.forward();

    // Navigate to Home / Main Nav after animation completes
    Future.delayed(const Duration(milliseconds: 3800), () {
      Get.offNamed(Routes.MAIN_NAV);
    });
  }

  void _generateParticles() {
    final random = Random();
    final list = <Particle>[];
    for (int i = 0; i < 30; i++) {
      list.add(
        Particle(
          x: random.nextDouble(),
          y: random.nextDouble(),
          radius: random.nextDouble() * 3 + 1.5,
          speedY: random.nextDouble() * 0.5 + 0.2,
          opacity: random.nextDouble() * 0.6 + 0.3,
          pulse: random.nextDouble() * pi,
        ),
      );
    }
    particles.value = list;
  }

  void toggleMute() {
    isMuted.value = !isMuted.value;
  }

  @override
  void onClose() {
    animationController.dispose();
    super.onClose();
  }
}
