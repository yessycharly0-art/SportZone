import 'package:flutter/material.dart';

class AppColors {
  static const Color fondo = Colors.white;
  static const Color superficie = Color(0xFFF3F4F6);
  static const Color superficieClara = Color(0xFFE5E7EB);
  static const Color naranja = Color(0xFFE8964A);
  static const Color marron = Color(0xFF7A5232);
  static const Color texto = Color(0xFF1A1C21);
  static const Color textoSecundario = Color(0xFF6B7280);
}

ThemeData buildSportZoneTheme() {
  final base = ThemeData.light(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.fondo,
    colorScheme: const ColorScheme.light(
      primary: AppColors.naranja,
      onPrimary: Colors.black,
      surface: AppColors.superficie,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.fondo,
      foregroundColor: AppColors.texto,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: AppColors.texto,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.naranja,
        foregroundColor: Colors.black,
        minimumSize: const Size.fromHeight(48),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.superficie,
      hintStyle: const TextStyle(
        color: AppColors.textoSecundario,
        fontSize: 13,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide.none,
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.fondo,
      selectedItemColor: AppColors.naranja,
      unselectedItemColor: AppColors.textoSecundario,
      type: BottomNavigationBarType.fixed,
    ),
  );
}
