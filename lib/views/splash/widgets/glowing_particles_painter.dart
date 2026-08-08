import 'dart:math';
import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';

class Particle {
  double x;
  double y;
  double radius;
  double speedY;
  double opacity;
  double pulse;

  Particle({
    required this.x,
    required this.y,
    required this.radius,
    required this.speedY,
    required this.opacity,
    required this.pulse,
  });
}

class GlowingParticlesPainter extends CustomPainter {
  final double animationValue;
  final List<Particle> particles;

  GlowingParticlesPainter({
    required this.animationValue,
    required this.particles,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (var particle in particles) {
      final currentY = (particle.y - (animationValue * particle.speedY * size.height)) % size.height;
      final currentOpacity = (sin(animationValue * pi * 2 + particle.pulse) * 0.3 + 0.7) * particle.opacity;

      final paint = Paint()
        ..color = AppColors.primaryRed.withOpacity(currentOpacity.clamp(0.0, 1.0))
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, particle.radius * 1.5);

      final strokePaint = Paint()
        ..color = Colors.white.withOpacity(currentOpacity * 0.6)
        ..style = PaintingStyle.fill;

      final position = Offset(particle.x * size.width, currentY);

      canvas.drawCircle(position, particle.radius * 2.5, paint);
      canvas.drawCircle(position, particle.radius * 0.8, strokePaint);
    }
  }

  @override
  bool shouldRepaint(covariant GlowingParticlesPainter oldDelegate) => true;
}
