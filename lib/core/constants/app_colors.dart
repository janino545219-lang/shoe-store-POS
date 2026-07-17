import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ── Brand (Soft Periwinkle) ────────────────────────────────────────────────
  static const Color primary = Color(0xFF6B70B0);           // Periwinkle
  static const Color primaryLight = Color(0xFFB0B4E0);      // Light lavender
  static const Color primaryContainer = Color(0xFFEBEBFC);  // Barely lavender
  static const Color onPrimary = Color(0xFFFFFFFF);

  // ── Secondary (Soft Mint) ──────────────────────────────────────────────────
  static const Color secondary = Color(0xFF84C8AC);          // Soft mint teal
  static const Color secondaryContainer = Color(0xFFD4F0E4); // Very light mint

  // ── Accent (Warm Peach) ───────────────────────────────────────────────────
  static const Color accent = Color(0xFFF8C8A0);             // Warm peach
  static const Color pink = Color(0xFFF4A8C4);               // Bubblegum pink

  // ── Backgrounds & Surfaces ────────────────────────────────────────────────
  static const Color background = Color(0xFFFFFFFF);         // Pure white
  static const Color surface = Color(0xFFFAFAFE);            // Barely lavender
  static const Color surfaceVariant = Color(0xFFF4F4FC);     // Very light lavender
  static const Color cardBackground = Color(0xFFFFFFFF);

  // ── Text (Navy, not brown) ────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFF2D2D4E);        // Dark navy
  static const Color textSecondary = Color(0xFF6B6B90);      // Blue-gray
  static const Color textHint = Color(0xFFC0C0E0);           // Light lavender-gray

  // ── Status ────────────────────────────────────────────────────────────────
  static const Color success = Color(0xFF7DCFAB);            // Soft mint green
  static const Color warning = Color(0xFFF8C880);            // Peach amber
  static const Color error = Color(0xFFF49898);              // Soft coral pink
  static const Color blueAccent = Color(0xFF90C8E8);         // Sky blue

  // ── Borders & Dividers ────────────────────────────────────────────────────
  static const Color border = Color(0xFFE4E4F0);             // Lavender-tinted
  static const Color divider = Color(0xFFEEEEFC);            // Subtle lavender

  // ── Legacy aliases ────────────────────────────────────────────────────────
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF2D2D4E);              // Dark navy
  static const Color grey = Color(0xFF9898B8);               // Blue-gray
  static const Color lightGrey = Color(0xFFF4F4FC);          // Very light lavender
  static const Color darkBrown = Color(0xFF1E1E3C);          // Very dark navy
  static const Color lightBrown = Color(0xFFC8CCE8);         // Light lavender
}
