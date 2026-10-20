import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ── Primary – Islamic Emerald ───────────────────────────────────────────────
  static const Color primary = Color(0xFF0BA483);
  static const Color primaryDark = Color(0xFF07745C);
  static const Color primaryLight = Color(0xFF3DC9A4);
  static const Color primarySurface = Color(0xFFE6F7F3);
  static const Color primarySurfaceDark = Color(0xFF0E2A22);

  // ── Secondary – Warm Gold ────────────────────────────────────────────────────
  static const Color secondary = Color(0xFFFDB417);
  static const Color secondaryDark = Color(0xFFD49B0F);
  static const Color secondaryLight = Color(0xFFFFCB47);
  static const Color secondarySurface = Color(0xFFFFF8E6);

  // ── Backgrounds ──────────────────────────────────────────────────────────────
  static const Color backgroundLight = Color(0xFFF5F0EB);
  static const Color backgroundDark = Color(0xFF0F1923);

  // ── Surfaces ─────────────────────────────────────────────────────────────────
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF1C2533);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color cardDark = Color(0xFF1E2D3D);

  // ── Text ─────────────────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textPrimaryDark = Color(0xFFE8E8EE);
  static const Color textSecondaryDark = Color(0xFF9CA3AF);

  // ── Misc ──────────────────────────────────────────────────────────────────────
  static const Color divider = Color(0xFFE5E7EB);
  static const Color dividerDark = Color(0xFF2D3748);
  static const Color error = Color(0xFFEF4444);
  static const Color success = Color(0xFF22C55E);

  // ── Gradients ─────────────────────────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0BA483), Color(0xFF076B52)],
  );

  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF0BA483), Color(0xFF065E47)],
  );

  static const LinearGradient headerGradientDark = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF084D3A), Color(0xFF0F1923)],
  );

  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFCB47), Color(0xFFFDB417)],
  );

  static const LinearGradient verseGradientLight = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFFFBF0), Color(0xFFF5F0EB)],
  );

  static const LinearGradient verseGradientDark = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF1E2D3D), Color(0xFF162230)],
  );

  // Theme-aware colours (card, text, header gradient...) are read with
  // `context.palette` (see core/models/color_model.dart).
}
