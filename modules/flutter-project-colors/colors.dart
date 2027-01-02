import 'package:flutter/material.dart';

/// Modern Pop Studio Palette (Brawl Stars × Subway Surfers × Modern Korean Casual UI)
class AppColors {
  // ── Luminous Studio Surfaces & Typography ──
  static const Color background = Color(0xFFF5F7FF);
  static const Color studioBg = Color(0xFFF5F7FF);
  static const Color studioSurface = Color(0xFFFFFFFF);
  static const Color studioSubtle = Color(0xFFEEF2FF);
  static const Color studioBorder = Color(0xFFDCE3FA);

  static const Color textPrimary = Color(0xFF181C32);
  static const Color textSecondary = Color(0xFF5E6687);
  static const Color textMuted = Color(0xFF8F98B8);

  // ── Primary & Secondary Brand Accents ──
  static const Color royalIndigo = Color(0xFF5B5FEF);
  static const Color royalViolet = Color(0xFF8B5CF6);
  static const Color primaryBevel = Color(0xFF3E42C7);

  static const Color amberStart = Color(0xFFFF9F1C);
  static const Color amberEnd = Color(0xFFFFBF3C);
  static const Color amberBevel = Color(0xFFD97706);

  static const Color emerald = Color(0xFF00C48C);
  static const Color emeraldBevel = Color(0xFF00966B);

  static const Color coral = Color(0xFFFF4D6D);
  static const Color coralBevel = Color(0xFFD62849);

  static const Color skyBlue = Color(0xFF00B4D8);
  static const Color gold = Color(0xFFFFB300);

  // Legacy aliases mapped to vibrant modern pop tones (never harsh 80s dark neon)
  static const Color surfaceDark = Color(0xFFFFFFFF);
  static const Color cardDark = Color(0xFFFFFFFF);
  static const Color neonCyan = Color(0xFF00B4D8);
  static const Color neonPurple = Color(0xFF7C3AED);
  static const Color neonPink = Color(0xFFFF4D6D);
  static const Color neonGreen = Color(0xFF00C48C);
  static const Color neonYellow = Color(0xFFFFB703);
  static const Color neonOrange = Color(0xFFFF7A00);
  static const Color neonBlue = Color(0xFF3B82F6);

  // ── Runway 2.5D Track Colors ──
  static const Color runwayTop = Color(0xFFF8F6F0);
  static const Color runwayBottom = Color(0xFFFFFDF9);
  static const Color runwayCurbLeft = Color(0xFF5B5FEF);
  static const Color runwayCurbRight = Color(0xFFFF4D6D);

  // ── Vibrant Glossy Acrylic Paint Stream Colors ──
  static const List<Color> paintColors = [
    Color(0xFFFF3E7F), // Berry Pop
    Color(0xFF00B4D8), // Cerulean Splash
    Color(0xFF00D68F), // Mint Gouache
    Color(0xFFFFB703), // Sunburst Yellow
    Color(0xFF8B5CF6), // Royal Violet
    Color(0xFFFF6B35), // Tangerine
    Color(0xFF3B82F6), // Cobalt Blue
    Color(0xFFEC4899), // Magenta Rose
  ];

  static const List<Color> feverColors = [
    Color(0xFFFF3E7F),
    Color(0xFFFF9F1C),
    Color(0xFFFFD166),
    Color(0xFF06D6A0),
    Color(0xFF118AB2),
    Color(0xFF8B5CF6),
  ];

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [royalIndigo, royalViolet],
  );

  static const LinearGradient amberGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [amberStart, amberEnd],
  );

  static List<BoxShadow> softCardShadow = [
    BoxShadow(
      color: const Color(0xFF2E3A6E).withValues(alpha: 0.08),
      blurRadius: 16,
      offset: const Offset(0, 6),
    ),
  ];
}
