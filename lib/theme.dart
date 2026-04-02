import 'package:flutter/material.dart';

class AppTheme {
  static const Color background = Color(0xFFEEEEEE);
  static const Color white = Colors.white;
  static const Color winGreen = Color(0xFF1B5E20);
  static const Color lossRed = Color(0xFF7B0000);
  static const Color drawGrey = Color(0xFF757575);
  static const Color noResultBrown = Color(0xFF5D4037);
  static const Color accentGreen = Color(0xFF2E7D32);
  static const Color accentYellow = Color(0xFFFFEB3B);
  static const Color darkText = Color(0xFF1A1A1A);
  static const Color primaryDark = Color(0xFF1A237E);
  static const Color wicketRed = Color(0xFF7B0000);
  static const Color timelineBlack = Color(0xFF212121);

  static ThemeData get theme => ThemeData(
    scaffoldBackgroundColor: background,
    fontFamily: 'Roboto',
    appBarTheme: const AppBarTheme(
      backgroundColor: background,
      elevation: 0,
      iconTheme: IconThemeData(color: darkText),
    ),
  );
}