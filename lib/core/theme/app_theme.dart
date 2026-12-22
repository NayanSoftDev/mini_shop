import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData light = ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff5365d9)),
    useMaterial3: true,
    scaffoldBackgroundColor: const Color(0xfff7f7fb),
    cardTheme: const CardThemeData(elevation: 0, margin: EdgeInsets.zero),
  );
  static ThemeData dark = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xff9ba6ff),
      brightness: Brightness.dark,
    ),
    useMaterial3: true,
    cardTheme: const CardThemeData(elevation: 0, margin: EdgeInsets.zero),
  );
}
