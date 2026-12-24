import 'package:flutter/material.dart';

class AppTheme {
  static const Color emerald = Color(0xFF1B5E4B);
  static const Color emeraldDark = Color(0xFF124033);
  static const Color creamBg = Color(0xFFF8F6F0);
  static const Color goldAccent = Color(0xFFC8A45D);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorSchemeSeed: emerald,
      scaffoldBackgroundColor: creamBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorSchemeSeed: emerald,
      scaffoldBackgroundColor: const Color(0xFF121615),
    );
  }
}
