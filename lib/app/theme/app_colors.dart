import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color primaryRed = Color(0xFFE50914);
  static const Color secondaryRed = Color(0xFFB81D24);
  static const Color darkRed = Color(0xFF831010);

  static const Color background = Color(0xFF0B0B0B);
  static const Color cardBackground = Color(0xFF141414);
  static const Color surfaceDark = Color(0xFF1A1A1A);
  static const Color surfaceLight = Color(0xFF2B2B2B);

  static const Color glassBackground = Color(0x1F222222);
  static const Color glassBorder = Color(0x33FFFFFF);
  static const Color glassHover = Color(0x33E50914);

  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB3B3B3);
  static const Color textMuted = Color(0xFF757575);

  static const Color imdbGold = Color(0xFFF5C518);
  static const Color ratingGreen = Color(0xFF46D369);

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryRed, secondaryRed],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroOverlayGradient = LinearGradient(
    colors: [
      Colors.transparent,
      Color(0x800B0B0B),
      Color(0xFF0B0B0B),
    ],
    stops: [0.0, 0.6, 1.0],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient top10RankGradient = LinearGradient(
    colors: [primaryRed, Color(0xFF59090C)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
