import 'package:flutter/material.dart';

class AppColors {
  // Orange & White Light Palette
  static const Color background = Color(0xFFF8FAFC); // Slate 50 (Off-white)
  static const Color cardBg = Color(0xFFFFFFFF); // Clean White
  static const Color cardBgSecondary = Color(0xFFF1F5F9); // Slate 100
  
  // Brand colors (Orange accents)
  static const Color primary = Color(0xFFF97316); // Orange 500
  static const Color primaryLight = Color(0xFFFB923C); // Orange 400
  static const Color accent = Color(0xFFEA580C); // Orange 600
  static const Color accentLight = Color(0xFFC2410C); // Orange 700
  
  // Light mode Dark Text colors
  static const Color textPrimary = Color(0xFF0F172A); // Slate 900
  static const Color textSecondary = Color(0xFF475569); // Slate 700
  static const Color textMuted = Color(0xFF94A3B8); // Slate 400
  
  // Semantic status colors
  static const Color success = Color(0xFF10B981); // Emerald 500
  static const Color warning = Color(0xFFF59E0B); // Amber 500
  static const Color error = Color(0xFFEF4444); // Red 500
  static const Color info = Color(0xFF06B6D4); // Cyan 500

  // Premium Gradients
  static const Gradient primaryGradient = LinearGradient(
    colors: [Color(0xFFF97316), Color(0xFFEA580C)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const Gradient accentGradient = LinearGradient(
    colors: [Color(0xFFFB923C), Color(0xFFF97316)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const Gradient darkGradient = LinearGradient(
    colors: [Color(0xFFF8FAFC), Color(0xFFE2E8F0)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
  
  static const Gradient glassGradient = LinearGradient(
    colors: [Colors.white70, Colors.white],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
