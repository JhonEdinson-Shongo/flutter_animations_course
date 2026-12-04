import 'package:flutter/material.dart';

class AppTheme {
  static const Color sand = Color(0xFFF6F1EB);
  static const Color ink = Color(0xFF1E2A3A);
  static const Color coral = Color(0xFFFF7A59);
  static const Color muted = Color(0xFF7D8794);
  static const Color white = Colors.white;

  static final ThemeData light = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: coral,
      primary: coral,
      surface: sand,
    ),
    scaffoldBackgroundColor: sand,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: ink,
      centerTitle: true,
      titleTextStyle: TextStyle(
        color: ink,
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
    ),
    textTheme: ThemeData.light().textTheme.apply(
          bodyColor: ink,
          displayColor: ink,
        ),
  );
}
