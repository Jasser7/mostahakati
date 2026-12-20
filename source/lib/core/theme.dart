import 'package:material_ui/material_ui.dart';

class Palette {
  static const ink = Color(0xFF12161F);
  static const surface = Color(0xFFFFFFFF);
  static const background = Color(0xFFF4F5F9);
  static const muted = Color(0xFF67707F);
  static const line = Color(0xFFE3E6EE);
  static const brand = Color(0xFF2547B8);
  static const brandSoft = Color(0xFFE6EBFB);
  static const green = Color(0xFF15803D);
  static const greenSoft = Color(0xFFE7F5EC);
  static const amber = Color(0xFFB45309);
  static const amberSoft = Color(0xFFFDF1E0);
  static const red = Color(0xFFB3261E);
  static const redSoft = Color(0xFFFBE9E7);
  static const violet = Color(0xFF6D28D9);
  static const violetSoft = Color(0xFFF1EAFE);

  static const darkBg = Color(0xFF0D1017);
  static const darkSurface = Color(0xFF171C26);
  static const darkLine = Color(0xFF28303D);
  static const darkInk = Color(0xFFF1F4F9);
  static const darkMuted = Color(0xFF98A2B3);
}

ThemeData buildTheme({bool dark = false}) {
  final base = ThemeData(useMaterial3: true, brightness: dark ? Brightness.dark : Brightness.light);
  final ink = dark ? Palette.darkInk : Palette.ink;
  return base.copyWith(
    scaffoldBackgroundColor: dark ? Palette.darkBg : Palette.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Palette.brand,
      primary: Palette.brand,
      surface: dark ? Palette.darkSurface : Palette.surface,
      brightness: dark ? Brightness.dark : Brightness.light,
    ),
    textTheme: TextTheme(
      headlineMedium: TextStyle(fontFamily: 'PlexArabic', fontWeight: FontWeight.w700, color: ink, fontSize: 24),
      titleLarge: TextStyle(fontFamily: 'PlexArabic', fontWeight: FontWeight.w700, color: ink, fontSize: 18),
      titleMedium: TextStyle(fontFamily: 'PlexArabic', fontWeight: FontWeight.w600, color: ink, fontSize: 15),
      bodyLarge: TextStyle(fontFamily: 'PlexArabic', color: ink, fontSize: 14, height: 1.6),
      bodyMedium: TextStyle(fontFamily: 'PlexArabic', color: ink, fontSize: 13, height: 1.5),
      bodySmall: TextStyle(fontFamily: 'PlexArabic', color: dark ? Palette.darkMuted : Palette.muted, fontSize: 11.5),
      labelLarge: TextStyle(fontFamily: 'PlexArabic', fontWeight: FontWeight.w600, color: ink),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: dark ? Palette.darkBg : Palette.background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      foregroundColor: ink,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: dark ? Palette.darkSurface : Palette.surface,
      indicatorColor: dark ? Palette.brand.withValues(alpha: 0.3) : Palette.brandSoft,
      surfaceTintColor: Colors.transparent,
      labelTextStyle: WidgetStatePropertyAll(TextStyle(
        fontFamily: 'PlexArabic',
        fontSize: 11.5,
        fontWeight: FontWeight.w600,
        color: ink,
      )),
    ),
    dividerTheme: DividerThemeData(color: dark ? Palette.darkLine : Palette.line, space: 1, thickness: 1),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: dark ? Palette.darkSurface : Palette.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: dark ? Palette.darkLine : Palette.line)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: dark ? Palette.darkLine : Palette.line)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Palette.brand, width: 1.6)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: Palette.brand,
        foregroundColor: Colors.white,
        minimumSize: const Size(0, 46),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontFamily: 'PlexArabic', fontWeight: FontWeight.w600, fontSize: 14),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: ink,
        minimumSize: const Size(0, 46),
        side: BorderSide(color: dark ? Palette.darkLine : Palette.line),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontFamily: 'PlexArabic', fontWeight: FontWeight.w600, fontSize: 14),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: Palette.brand,
        textStyle: const TextStyle(fontFamily: 'PlexArabic', fontWeight: FontWeight.w600, fontSize: 13),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: dark ? Palette.darkSurface : Palette.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      titleTextStyle: TextStyle(fontFamily: 'PlexArabic', fontWeight: FontWeight.w700, fontSize: 17, color: ink),
      contentTextStyle: TextStyle(fontFamily: 'PlexArabic', fontSize: 13.5, height: 1.6, color: ink),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: ink,
      contentTextStyle: TextStyle(fontFamily: 'PlexArabic', color: dark ? Palette.darkBg : Colors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}
