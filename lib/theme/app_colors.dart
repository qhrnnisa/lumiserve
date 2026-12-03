import 'package:flutter/material.dart';

/// LumiServe colour palette: midnight indigo + coral/peach glow + mint.
class AppColors {
  AppColors._();

  static const Color ink = Color(0xFF1A1033);
  static const Color night = Color(0xFF241A4D);
  static const Color dusk = Color(0xFF3B2477);
  static const Color violet = Color(0xFF5B3FD9);
  static const Color coral = Color(0xFFFF7A59);
  static const Color peach = Color(0xFFFFB38A);
  static const Color mint = Color(0xFF3CCFB4);

  static const Color surface = Color(0xFFF6F4FB);
  static const Color inputFill = Color(0xFFF8F7FC);
  static const Color inputBorder = Color(0xFFE4E0F0);
  static const Color textDark = Color(0xFF1E1B2E);
  static const Color textMuted = Color(0xFF6E6A80);
  static const Color error = Color(0xFFE5484D);
  static const Color success = Color(0xFF2BA471);

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [ink, night, dusk],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [coral, peach],
  );
}
