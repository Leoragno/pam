import 'package:flutter/material.dart';

abstract final class AppColors {
  static const Color primary = Color(0xFF1A73E8);
  static const Color primaryDark = Color(0xFF8AB4F8);
  static const Color secondary = Color(0xFF00BFA5);
  static const Color accent = Color(0xFFFF6D00);

  static const Color backgroundLight = Color(0xFFF8F9FA);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color textPrimaryLight = Color(0xFF1F1F1F);
  static const Color textSecondaryLight = Color(0xFF5F6368);
  static const Color dividerLight = Color(0xFFE8EAED);

  static const Color backgroundDark = Color(0xFF121212);
  static const Color surfaceDark = Color(0xFF1E1E1E);
  static const Color textPrimaryDark = Color(0xFFE8EAED);
  static const Color textSecondaryDark = Color(0xFF9AA0A6);
  static const Color dividerDark = Color(0xFF3C4043);

  static const Color success = Color(0xFF34A853);
  static const Color warning = Color(0xFFFBBC04);
  static const Color error = Color(0xFFEA4335);
  static const Color offline = Color(0xFF9E9E9E);

  static const Color chipSelected = primary;
  static const Color chipUnselected = Color(0xFFF1F3F4);
  static const Color chipUnselectedDark = Color(0xFF2D2D2D);

  static Color categoryColor(String category) {
    return switch (category) {
      'restaurant' => const Color(0xFFE8710A),
      'bar' => const Color(0xFF8E24AA),
      'fuel' => const Color(0xFF5C6BC0),
      'parking' => const Color(0xFF546E7A),
      'supermarket' => const Color(0xFF43A047),
      'pharmacy' => const Color(0xFFE53935),
      'bank' => const Color(0xFF1E88E5),
      'hotel' => const Color(0xFF6D4C41),
      'hospital' => const Color(0xFFD32F2F),
      'school' => const Color(0xFF3949AB),
      'shop' => const Color(0xFF00897B),
      'attraction' => const Color(0xFFF4511E),
      'transit' => const Color(0xFF039BE5),
      'public_service' => const Color(0xFF757575),
      _ => primary,
    };
  }
}
