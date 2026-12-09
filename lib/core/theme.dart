import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const primary = Color(0xFF1D4ED8);
  static const accent = Color(0xFFE66B1F);
  static const border = Color(0xFFE2E8F0);
  static const muted = Color(0xFF475569);
  static const positive = Color(0xFF15803D);
  static const positiveBg = Color(0xFFDCFCE7);
  static const neutral = Color(0xFFB45309);
  static const neutralBg = Color(0xFFFEF3C7);
  static const negative = Color(0xFFB91C1C);
  static const negativeBg = Color(0xFFFEE2E2);
  static const synced = Color(0xFF0F766E);
  static const syncedBg = Color(0xFFCCFBF1);
  static const pending = Color(0xFFC2410C);
  static const pendingBg = Color(0xFFFFEDD5);

  static ThemeData get light => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: primary, primary: primary),
    scaffoldBackgroundColor: const Color(0xFFF6F8FB),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: border),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      isDense: true,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: border),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        disabledBackgroundColor: primary.withValues(alpha: 0.4),
        disabledForegroundColor: Colors.white70,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
  );
}
