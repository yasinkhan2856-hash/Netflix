import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../viewmodels/splash_controller.dart';
import '../shared/custom_network_image.dart';
import 'widgets/glowing_particles_painter.dart';

class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(SplashController());

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Slowly zooming movie backdrop image
          AnimatedBuilder(
            animation: controller.scaleAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: controller.scaleAnimation.value,
                child: child,
              );
            },
            child: SizedBox.expand(
              child: CustomNetworkImage(
                imageUrl:
                    'https://images.unsplash.com/photo-1542751371-adc38448a05e?w=1200&auto=format&fit=crop&q=80',
                fit: BoxFit.cover,
              ),
            ),
          ),

          // Dark Gradient Overlay & Vignette
          Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 1.2,
                colors: [
                  Colors.black.withOpacity(0.5),
                  AppColors.background.withOpacity(0.95),
                  AppColors.background,
                ],
              ),
            ),
          ),

          // Glowing Particles Layer
          AnimatedBuilder(
            animation: controller.animationController,
            builder: (context, child) {
              return CustomPaint(
                size: Size.infinite,
                painter: GlowingParticlesPainter(
                  animationValue: controller.animationController.value,
                  particles: controller.particles,
                ),
              );
            },
          ),

          // Cinematic Logo Fade In & Reveal
          Center(
            child: AnimatedBuilder(
              animation: controller.logoFadeAnimation,
              builder: (context, child) {
                return Opacity(
                  opacity: controller.logoFadeAnimation.value,
                  child: Transform.scale(
                    scale: 0.8 + (controller.logoFadeAnimation.value * 0.2),
                    child: child,
                  ),
                );
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Stylized Netflix-like MovieBox N Logo
                  Container(
                    width: 90,
                    height: 100,
                    decoration: BoxDecoration(
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryRed.withOpacity(0.8),
                          blurRadius: 35,
                          spreadRadius: 8,
                        ),
                      ],
                    ),
                    child: CustomPaint(
                      painter: _LogoNPainter(),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'MOVIEBOX',
                    style: AppTypography.displayLarge.copyWith(
                      letterSpacing: 6.0,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          color: AppColors.primaryRed,
                          blurRadius: 15,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'PREMIUM CINEMATIC STREAMING',
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.textSecondary,
                      letterSpacing: 3.0,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Sound/Music Icon toggle at bottom right
          Positioned(
            bottom: 40,
            right: 24,
            child: Obx(
              () => GestureDetector(
                onTap: controller.toggleMute,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.glassBorder),
                  ),
                  child: Icon(
                    controller.isMuted.value
                        ? Icons.volume_off_rounded
                        : Icons.volume_up_rounded,
                    color: AppColors.primaryRed,
                    size: 22,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LogoNPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;

    final barWidth = width * 0.28;

    final leftBarPaint = Paint()
      ..color = AppColors.darkRed
      ..style = PaintingStyle.fill;

    final rightBarPaint = Paint()
      ..color = AppColors.secondaryRed
      ..style = PaintingStyle.fill;

    final centerBarPaint = Paint()
      ..color = AppColors.primaryRed
      ..style = PaintingStyle.fill;

    // Left vertical bar
    canvas.drawRect(Rect.fromLTWH(0, 0, barWidth, height), leftBarPaint);

    // Right vertical bar
    canvas.drawRect(
        Rect.fromLTWH(width - barWidth, 0, barWidth, height), rightBarPaint);

    // Diagonal bar connecting top-left to bottom-right
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(barWidth, 0)
      ..lineTo(width, height)
      ..lineTo(width - barWidth, height)
      ..close();

    canvas.drawPath(path, centerBarPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
