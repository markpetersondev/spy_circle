import 'package:flutter/material.dart';

/// The Spy Circle palette: a dark spy-command-center atmosphere.
abstract final class AppColors {
  static const Color background = Color(0xFF0A0D16);
  static const Color surface = Color(0xFF141927);
  static const Color surfaceElevated = Color(0xFF1B2233);
  static const Color primary = Color(0xFF8B5CF6);
  static const Color secondary = Color(0xFF2DD4BF);
  static const Color danger = Color(0xFFEF4444);
  static const Color gold = Color(0xFFFBBF24);
  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color border = Color(0xFF2A3348);

  static const Gradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
  );

  static const Gradient dangerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFEF4444), Color(0xFFB91C1C)],
  );
}
