import 'package:flutter/material.dart';

/// Identidad visual del Recetario, tomada de la mascota (un gato chef abisinio).
class AppTheme {
  static const cream = Color(0xFFFFF8F0); // fondo
  static const terracotta = Color(0xFFE76F51); // pañuelo del Chef
  static const sage = Color(0xFF6F8F7A); // ojos del Chef
  static const golden = Color(0xFFC2924C); // pelaje
  static const brown = Color(0xFF3B2A20); // texto
  static const quickOrange = Color(0xFFF4A261); // insignia "Rápida"

  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: terracotta,
      primary: terracotta,
      onPrimary: Colors.white,
      secondary: sage,
      onSecondary: Colors.white,
      tertiary: golden,
      onTertiary: Colors.white,
      surface: cream,
      onSurface: brown,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: cream,
      appBarTheme: const AppBarTheme(
        backgroundColor: cream,
        foregroundColor: brown,
        centerTitle: false,
        elevation: 0,
        titleTextStyle: TextStyle(
          color: brown,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 1,
        clipBehavior: Clip.antiAlias, // la foto respeta las esquinas redondas
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: terracotta,
        foregroundColor: Colors.white,
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
