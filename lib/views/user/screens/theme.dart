import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Brand Accents
  static const Color accent = Color(0xFF2563EB);
  static const Color accentDark = Color(0xFF1D4ED8);
  static const Color accentLight = Color(0xFF60A5FA);
  static const Color accentSoft = Color(0xFFEFF6FF);

  // Semantic Accents
  static const Color gold = Color(0xFFF59E0B);
  static const Color emerald = Color(0xFF10B981);
  static const Color crimson = Color(0xFFEF4444);

  // Light Mode Palette
  static const Color lightBg = Color(0xFFF8F7F4);
  static const Color lightCard = Colors.white;
  static const Color lightSurfaceMuted = Color(0xFFF1EFEA);
  static const Color lightBorder = Color(0xFFE7E3DC);
  static const Color lightText = Color(0xFF111827);
  static const Color lightMuted = Color(0xFF6B7280);

  // Dark Mode Palette
  static const Color darkBg = Color(0xFF0B0D12);
  static const Color darkCard = Color(0xFF151922);
  static const Color darkSurfaceMuted = Color(0xFF1E2430);
  static const Color darkBorder = Color(0xFF262D3B);
  static const Color darkText = Color(0xFFF9FAFB);
  static const Color darkMuted = Color(0xFF9CA3AF);

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color border(BuildContext context) =>
      isDark(context) ? darkBorder : lightBorder;

  static Color mutedSurface(BuildContext context) =>
      isDark(context) ? darkSurfaceMuted : lightSurfaceMuted;

  static Color mutedText(BuildContext context) =>
      isDark(context) ? darkMuted : lightMuted;
}

ThemeData lightTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.light,
  scaffoldBackgroundColor: AppColors.lightBg,
  cardColor: AppColors.lightCard,
  dividerColor: AppColors.lightBorder,
  colorScheme: const ColorScheme.light(
    surface: AppColors.lightBg,
    primary: AppColors.accent,
    onPrimary: Colors.white,
    secondary: AppColors.lightText,
    onSecondary: Colors.white,
    onSurface: AppColors.lightText,
    error: AppColors.crimson,
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: AppColors.lightBg,
    foregroundColor: AppColors.lightText,
    elevation: 0,
    scrolledUnderElevation: 0,
    centerTitle: true,
    titleTextStyle: TextStyle(
      color: AppColors.lightText,
      fontSize: 19,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.3,
    ),
  ),
  cardTheme: CardThemeData(
    color: AppColors.lightCard,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: const BorderSide(color: AppColors.lightBorder, width: 1),
    ),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.accent,
      foregroundColor: Colors.white,
      elevation: 0,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      textStyle: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.1,
      ),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: AppColors.lightCard,
    hintStyle: const TextStyle(color: AppColors.lightMuted, fontSize: 14),
    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: AppColors.lightBorder),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: AppColors.lightBorder),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
    ),
  ),
  snackBarTheme: SnackBarThemeData(
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    backgroundColor: AppColors.lightText,
    contentTextStyle: const TextStyle(color: Colors.white, fontSize: 14),
  ),
  bottomSheetTheme: const BottomSheetThemeData(
    backgroundColor: AppColors.lightCard,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
  ),
  bottomNavigationBarTheme: const BottomNavigationBarThemeData(
    backgroundColor: AppColors.lightCard,
    selectedItemColor: AppColors.accent,
    unselectedItemColor: AppColors.lightMuted,
    elevation: 0,
  ),
  textTheme: const TextTheme(
    headlineMedium: TextStyle(
      color: AppColors.lightText,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.5,
    ),
    titleLarge: TextStyle(
      color: AppColors.lightText,
      fontWeight: FontWeight.w700,
    ),
    bodyLarge: TextStyle(color: AppColors.lightText),
    bodyMedium: TextStyle(color: AppColors.lightText),
  ),
);

ThemeData darkTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  scaffoldBackgroundColor: AppColors.darkBg,
  cardColor: AppColors.darkCard,
  dividerColor: AppColors.darkBorder,
  colorScheme: const ColorScheme.dark(
    surface: AppColors.darkBg,
    primary: AppColors.accentLight,
    onPrimary: Color(0xFF08101E),
    secondary: AppColors.darkText,
    onSecondary: AppColors.darkBg,
    onSurface: AppColors.darkText,
    error: AppColors.crimson,
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: AppColors.darkBg,
    foregroundColor: AppColors.darkText,
    elevation: 0,
    scrolledUnderElevation: 0,
    centerTitle: true,
    titleTextStyle: TextStyle(
      color: AppColors.darkText,
      fontSize: 19,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.3,
    ),
  ),
  cardTheme: CardThemeData(
    color: AppColors.darkCard,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: const BorderSide(color: AppColors.darkBorder, width: 1),
    ),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.accent,
      foregroundColor: Colors.white,
      elevation: 0,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      textStyle: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.1,
      ),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: AppColors.darkCard,
    hintStyle: const TextStyle(color: AppColors.darkMuted, fontSize: 14),
    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: AppColors.darkBorder),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: AppColors.darkBorder),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: AppColors.accentLight, width: 1.5),
    ),
  ),
  snackBarTheme: SnackBarThemeData(
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    backgroundColor: AppColors.darkSurfaceMuted,
    contentTextStyle: const TextStyle(color: AppColors.darkText, fontSize: 14),
  ),
  bottomSheetTheme: const BottomSheetThemeData(
    backgroundColor: AppColors.darkCard,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
  ),
  bottomNavigationBarTheme: const BottomNavigationBarThemeData(
    backgroundColor: AppColors.darkCard,
    selectedItemColor: AppColors.accentLight,
    unselectedItemColor: AppColors.darkMuted,
    elevation: 0,
  ),
  textTheme: const TextTheme(
    headlineMedium: TextStyle(
      color: AppColors.darkText,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.5,
    ),
    titleLarge: TextStyle(
      color: AppColors.darkText,
      fontWeight: FontWeight.w700,
    ),
    bodyLarge: TextStyle(color: AppColors.darkText),
    bodyMedium: TextStyle(color: AppColors.darkText),
  ),
);
