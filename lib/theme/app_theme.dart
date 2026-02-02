import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // 古风配色
  static const Color ricePaper = Color(0xFFF7F2E7); // 宣纸底色
  static const Color inkBlack = Color(0xFF2B2B2B); // 墨色
  static const Color cinnabar = Color(0xFFA83636); // 朱砂红
  static const Color jadeGreen = Color(0xFF5D7A68); // 玉色
  static const Color woodBrown = Color(0xFF5D4037); // 木色
  static const Color faintGold = Color(0xFFD4AF37); // 淡金

  /// 获取当前适配背景的颜色
  static Color getAdaptiveSurface(Color? seed) {
    // 简单逻辑：如果背景是深色，返回浅色半透明，否则返回白色半透明
    if (seed != null && seed.computeLuminance() < 0.5) {
       return Colors.white.withValues(alpha: 0.1);
    }
    return Colors.white.withValues(alpha: 0.6);
  }

  static ThemeData get themeData {
    return ThemeData(
      primaryColor: inkBlack,
      scaffoldBackgroundColor: ricePaper,
      colorScheme: ColorScheme.fromSeed(
        seedColor: inkBlack,
        primary: inkBlack,
        secondary: cinnabar,
        surface: ricePaper,
      ),
      textTheme: TextTheme(
        displayLarge: _fontStyle(32, FontWeight.bold, inkBlack),
        displayMedium: _fontStyle(24, FontWeight.bold, inkBlack),
        bodyLarge: _fontStyle(18, FontWeight.normal, inkBlack),
        bodyMedium: _fontStyle(16, FontWeight.normal, inkBlack),
        titleMedium: _fontStyle(20, FontWeight.w600, woodBrown),
      ),
      cardTheme: CardThemeData(
        color: Colors.white.withValues(alpha: 0.9),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: woodBrown, width: 1),
        ),
      ),
    );
  }

  static TextStyle _fontStyle(double size, FontWeight weight, Color color) {
    return TextStyle(
      fontSize: size,
      fontWeight: weight,
      color: color,
      fontFamily: 'MaShanZheng',
    );
  }
  
  static TextStyle get bodyTextStyle => TextStyle(
      fontSize: 18,
      color: inkBlack,
      height: 1.5,
      fontFamily: 'LongCang',
  );
}
