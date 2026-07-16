import 'package:flutter/material.dart';

class ThemeManager {
  static String activeTheme = "default";
  static String activePaperSkin = "default";

  static List<Color> getGradientColors() {
    if (activeTheme == 'sakura_theme') {
      return const [
        Color(0xFFD84F75),
        Color(0xFFE56A8F),
        Color(0xFFF28CA9),
        Color(0xFFFFB0C5),
      ];
    } else if (activeTheme == 'forest_theme') {
      return const [
        Color(0xFF1E4D2B),
        Color(0xFF2E6F40),
        Color(0xFF3F9156),
        Color(0xFF5CB776),
      ];
    } else if (activeTheme == 'dark_theme') {
      return const [
        Color(0xFF121212),
        Color(0xFF1E1E1E),
        Color(0xFF2C2C2C),
        Color(0xFF3A3A3A),
      ];
    }
    // Default Purple Theme
    return const [
      Color(0xFF3D2658),
      Color(0xFF6B2F68),
      Color(0xFF9E3F7C),
      Color(0xFFC1498C),
    ];
  }
}
