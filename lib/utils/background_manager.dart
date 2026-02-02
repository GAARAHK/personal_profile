import 'package:flutter/material.dart';

enum BackgroundStyle {
  ricePaper, // 宣纸
  inkWash,   // 水墨
  mistyRain, // 烟雨
  bambooGreen, // 竹青
}

class BackgroundConfig {
  final BackgroundStyle style;
  final String name;
  final List<Color> colors;
  final IconData icon;
  final Color themeColor;

  const BackgroundConfig({
    required this.style,
    required this.name,
    required this.colors,
    required this.icon,
    required this.themeColor,
  });

  static const List<BackgroundConfig> presets = [
    BackgroundConfig(
      style: BackgroundStyle.ricePaper,
      name: "宣纸",
      colors: [Color(0xFFF7F2E7), Color(0xFFE0D8C8)],
      icon: Icons.article_outlined,
      themeColor: Color(0xFF5D4037), // Wood Brown
    ),
    BackgroundConfig(
      style: BackgroundStyle.inkWash,
      name: "水墨",
      colors: [Color(0xFFE6E6E6), Color(0xFF9E9E9E), Color(0xFF424242)],
      icon: Icons.opacity,
       themeColor: Color(0xFF2B2B2B), // Ink Black
    ),
    BackgroundConfig(
      style: BackgroundStyle.mistyRain,
      name: "烟雨",
      colors: [Color(0xFFE3F2FD), Color(0xFFBBDEFB), Color(0xFF90CAF9)],
      icon: Icons.grain,
      themeColor: Color(0xFF1565C0), // Blue 800
    ),
     BackgroundConfig(
      style: BackgroundStyle.bambooGreen,
      name: "竹青",
      colors: [Color(0xFFE8F5E9), Color(0xFFC8E6C9), Color(0xFFA5D6A7)],
      icon: Icons.grass,
      themeColor: Color(0xFF2E7D32), // Green 800
    ),
  ];

  static BackgroundConfig getConfig(BackgroundStyle style) {
    return presets.firstWhere((element) => element.style == style, orElse: () => presets[0]);
  }
}
