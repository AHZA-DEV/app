import 'package:flutter/material.dart';

/// Palet warna utama ROUTINE (energik: hijau, biru, oranye).
class AppColors {
  AppColors._();

  // Brand primary
  static const Color primary = Color(0xFF22C55E); // Hijau segar
  static const Color primaryDark = Color(0xFF16A34A);
  static const Color accentBlue = Color(0xFF3B82F6);
  static const Color accentOrange = Color(0xFFF97316);

  // Surface
  static const Color lightBg = Color(0xFFF8FAFC);
  static const Color lightSurface = Color(0xFFFFFFFF);

  static const Color darkBg = Color(0xFF0B1220);
  static const Color darkSurface = Color(0xFF111827);

  static const Color textPrimaryLight = Color(0xFF0F172A);
  static const Color textSecondaryLight = Color(0xFF475569);
  static const Color textPrimaryDark = Color(0xFFF1F5F9);
  static const Color textSecondaryDark = Color(0xFF94A3B8);

  // Habit card color palette (untuk user pilih)
  static const List<Color> habitColors = [
    Color(0xFF22C55E), // green
    Color(0xFF3B82F6), // blue
    Color(0xFFF97316), // orange
    Color(0xFFEF4444), // red
    Color(0xFF8B5CF6), // purple
    Color(0xFFEC4899), // pink
    Color(0xFF14B8A6), // teal
    Color(0xFFEAB308), // yellow
    Color(0xFF6366F1), // indigo
    Color(0xFF0EA5E9), // sky
    Color(0xFF84CC16), // lime
    Color(0xFFA855F7), // violet
  ];

  static Color heatmap(int intensity) {
    // intensity 0..4
    switch (intensity) {
      case 0:
        return const Color(0xFFE5E7EB);
      case 1:
        return const Color(0xFFBBF7D0);
      case 2:
        return const Color(0xFF86EFAC);
      case 3:
        return const Color(0xFF4ADE80);
      case 4:
      default:
        return const Color(0xFF16A34A);
    }
  }
}
