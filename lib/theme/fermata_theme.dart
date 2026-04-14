import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'fermata_colors.dart';

ThemeData buildFermataTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.light,
    primary: FermataColors.primary,
    onPrimary: FermataColors.onPrimary,
    primaryContainer: FermataColors.primaryContainer,
    onPrimaryContainer: FermataColors.onPrimaryContainer,
    secondary: FermataColors.secondary,
    onSecondary: FermataColors.onSecondary,
    secondaryContainer: FermataColors.secondaryContainer,
    onSecondaryContainer: FermataColors.onSecondaryContainer,
    tertiary: FermataColors.tertiary,
    onTertiary: FermataColors.onPrimary,
    error: Color(0xFFBA1A1A),
    onError: Colors.white,
    surface: FermataColors.surface,
    onSurface: FermataColors.onSurface,
    onSurfaceVariant: FermataColors.onSurfaceVariant,
    outline: FermataColors.outline,
    outlineVariant: FermataColors.outlineVariant,
    shadow: FermataColors.onSurface,
    scrim: FermataColors.onSurface,
    inverseSurface: Color(0xFF303030),
    onInverseSurface: Color(0xFFF3F0EF),
    inversePrimary: Color(0xFFFFB86C),
    surfaceTint: FermataColors.primary,
  );

  final body = GoogleFonts.workSansTextTheme().apply(
    bodyColor: FermataColors.onSurface,
    displayColor: FermataColors.onSurface,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: FermataColors.surface,
    splashFactory: InkRipple.splashFactory,
    textTheme: body.copyWith(
      displayLarge: GoogleFonts.epilogue(
        fontSize: 120,
        fontWeight: FontWeight.w800,
        height: 1,
        letterSpacing: -2,
        color: FermataColors.onSurface,
      ),
      headlineLarge: GoogleFonts.epilogue(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: FermataColors.onSurface,
      ),
      headlineMedium: GoogleFonts.epilogue(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        color: FermataColors.onSurface,
      ),
      titleLarge: GoogleFonts.workSans(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ),
      labelSmall: GoogleFonts.workSans(
        fontSize: 10,
        fontWeight: FontWeight.w500,
        letterSpacing: 2,
      ),
    ),
    appBarTheme: AppBarTheme(
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: FermataColors.surface,
      foregroundColor: FermataColors.onSurface,
      titleTextStyle: GoogleFonts.epilogue(
        fontSize: 24,
        fontWeight: FontWeight.w800,
        color: FermataColors.onSurface,
      ),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: FermataColors.primary,
      inactiveTrackColor: FermataColors.surfaceContainerHighest,
      thumbColor: FermataColors.primary,
      overlayColor: FermataColors.primaryContainer.withValues(alpha: 0.3),
      trackHeight: 4,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: FermataColors.surfaceContainerLow,
      indicatorColor: FermataColors.secondaryContainer.withValues(alpha: 0.55),
      surfaceTintColor: Colors.transparent,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return GoogleFonts.workSans(
          fontSize: 11,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? FermataColors.onSurface : FermataColors.onSurfaceVariant,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: selected ? FermataColors.primary : FermataColors.onSurfaceVariant,
          size: 24,
        );
      }),
    ),
  );
}
