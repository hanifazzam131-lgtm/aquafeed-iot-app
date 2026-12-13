import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryOcean = Color(0xFF0088CC);
  static const Color accentTeal = Color(0xFF00B4D8);
  static const Color fullGreen = Color(0xFF0EA5E9);
  static const Color fullEmerald = Color(0xFF10B981);
  static const Color mediumAmber = Color(0xFFF59E0B);
  static const Color mediumOrange = Color(0xFFEA580C);
  static const Color lowRed = Color(0xFFEF4444);
  static const Color lowDarkRed = Color(0xFFB91C1C);

  static ThemeData lightTheme() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: primaryOcean,
      brightness: Brightness.light,
      surface: const Color(0xFFFFFFFF),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: const Color(0xFFF0F5FA),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFF0F5FA),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: const Color(0xFFDCE6F2).withValues(alpha: 0.9)),
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: primaryOcean,
        inactiveTrackColor: primaryOcean.withValues(alpha: 0.16),
        thumbColor: primaryOcean,
        overlayColor: primaryOcean.withValues(alpha: 0.15),
        trackHeight: 6,
      ),
    );
  }

  static ThemeData darkTheme() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: accentTeal,
      brightness: Brightness.dark,
      surface: const Color(0xFF121C2D),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: const Color(0xFF09111E),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF09111E),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFF121C2D),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: const Color(0xFF1E2D45).withValues(alpha: 0.9)),
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: accentTeal,
        inactiveTrackColor: accentTeal.withValues(alpha: 0.2),
        thumbColor: accentTeal,
        overlayColor: accentTeal.withValues(alpha: 0.18),
        trackHeight: 6,
      ),
    );
  }

  static Color statusColor(int persen) {
    if (persen < 20) return lowRed;
    if (persen < 50) return mediumAmber;
    return fullEmerald;
  }

  static List<Color> tankGradient(int persen) {
    if (persen < 20) {
      return const [Color(0xFFFF6B6B), Color(0xFFDC2626)];
    }
    if (persen < 50) {
      return const [Color(0xFFFBBF24), Color(0xFFEA580C)];
    }
    return const [Color(0xFF22D3EE), Color(0xFF0EA5E9), Color(0xFF059669)];
  }
}
