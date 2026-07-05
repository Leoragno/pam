import 'package:flutter/material.dart';

abstract final class AppColors {
  // Brand Colors (Tailwind inspired)
  static const Color primary = Color(0xFF3B82F6); // Blue 500
  static const Color primaryDark = Color(0xFF60A5FA); // Blue 400
  static const Color secondary = Color(0xFF14B8A6); // Teal 500
  static const Color accent = Color(0xFF8B5CF6); // Violet 500
  static const Color orange = Color(0xFFF97316); // Orange 500

  // Neutral Colors - Light Mode
  static const Color backgroundLight = Color(0xFFF8FAFC);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color textPrimaryLight = Color(0xFF0F172A);
  static const Color textSecondaryLight = Color(0xFF64748B);
  static const Color dividerLight = Color(0xFFE2E8F0);

  // Neutral Colors - Dark Mode (Deep Slate)
  static const Color backgroundDark = Color(0xFF020617); // Slate 950
  static const Color surfaceDark = Color(0xFF0F172A); // Slate 900
  static const Color textPrimaryDark = Color(0xFFF8FAFC);
  static const Color textSecondaryDark = Color(0xFF94A3B8);
  static const Color dividerDark = Color(0xFF1E293B);

  // Functional Colors
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFEAB308);
  static const Color error = Color(0xFFEF4444);
  static const Color offline = Color(0xFF64748B);

  // Glass specific
  static const Color glassBaseLight = Color(0xCCFFFFFF);
  static const Color glassBaseDark = Color(0xD90F172A);
  static const Color glassBorderLight = Color(0x1A0F172A);
  static const Color glassBorderDark = Color(0x1AFFFFFF);

  static const Color chipSelected = primary;
  static const Color chipUnselected = Color(0x1A64748B);
  static const Color chipUnselectedDark = Color(0x1AFFFFFF);

  static Color categoryColor(String category) {
    return switch (category) {
      'restaurant' => const Color(0xFFEF4444),
      'bar' => const Color(0xFFF59E0B),
      'fuel' => const Color(0xFF0EA5E9),
      'parking' => primary,
      'supermarket' => const Color(0xFF22C55E),
      'pharmacy' => const Color(0xFF10B981),
      'bank' => const Color(0xFF16A34A),
      'hotel' => const Color(0xFF8B5CF6),
      'hospital' => const Color(0xFFEF4444),
      'school' => const Color(0xFF0EA5E9),
      'shop' => const Color(0xFFEC4899),
      'attraction' => const Color(0xFFF97316),
      'transit' => const Color(0xFFF97316),
      'public_service' => const Color(0xFF64748B),
      _ => primary,
    };
  }
}
