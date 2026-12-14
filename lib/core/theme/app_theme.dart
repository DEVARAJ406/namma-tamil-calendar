import 'package:flutter/material.dart';

class AppTheme {
  static const Color templeMaroon = Color(0xFF8B1E1E);
  static const Color templeGold = Color(0xFFD97706);
  static const Color warmCream = Color(0xFFFCFAF7);
  static const Color auspiciousGreen = Color(0xFF1B7A43);
  static const Color holidayRed = Color(0xFFC62828);
  static const Color saffronAmber = Color(0xFFC47A32);

  static ThemeData lightTheme(double fontScale) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: templeMaroon,
        primary: templeMaroon,
        secondary: templeGold,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: warmCream,
    );

    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: templeMaroon,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 1.5,
        shadowColor: Colors.black12,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFFEEDFD0)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: templeMaroon.withValues(alpha: 0.14),
        labelTextStyle: WidgetStateProperty.all(
          TextStyle(
            fontSize: 12 * fontScale.clamp(0.9, 1.15),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  static ThemeData darkTheme(double fontScale) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFFCE9559),
        primary: const Color(0xFFE59866),
        secondary: const Color(0xFFF5B041),
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: const Color(0xFF1C1816),
    );

    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF28211E),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFF26211E),
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFF3A312C)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFF221D1A),
        indicatorColor: const Color(0xFFE59866).withValues(alpha: 0.2),
        labelTextStyle: WidgetStateProperty.all(
          TextStyle(
            fontSize: 12 * fontScale.clamp(0.9, 1.15),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
