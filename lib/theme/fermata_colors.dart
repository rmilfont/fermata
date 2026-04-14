import 'package:flutter/material.dart';

/// Tokens from `telas/fermata_tempo/DESIGN.md` and HTML mocks.
abstract final class FermataColors {
  static const Color surface = Color(0xFFFCF9F8);
  static const Color onSurface = Color(0xFF1B1B1B);
  static const Color onSurfaceVariant = Color(0xFF534436);
  static const Color primary = Color(0xFF895100);
  static const Color primaryContainer = Color(0xFFEA9939);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onPrimaryContainer = Color(0xFF5E3600);
  static const Color secondary = Color(0xFF006E29);
  static const Color secondaryContainer = Color(0xFF63FC81);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color onSecondaryContainer = Color(0xFF00732B);
  static const Color tertiary = Color(0xFF745B00);
  static const Color surfaceContainerLow = Color(0xFFF6F3F2);
  static const Color surfaceContainer = Color(0xFFF0EDED);
  static const Color surfaceContainerHigh = Color(0xFFEAE7E7);
  static const Color surfaceContainerHighest = Color(0xFFE5E2E1);
  static const Color surfaceVariant = Color(0xFFE5E2E1);
  static const Color outline = Color(0xFF857464);
  static const Color outlineVariant = Color(0xFFD8C3B1);

  static List<BoxShadow> ambientFloat = [
    BoxShadow(
      color: onSurface.withValues(alpha: 0.06),
      blurRadius: 24,
      offset: const Offset(0, 24),
    ),
  ];

  static List<BoxShadow> bottomNavShadow = [
    BoxShadow(
      color: onSurface.withValues(alpha: 0.04),
      blurRadius: 24,
      offset: const Offset(0, -12),
    ),
  ];
}
