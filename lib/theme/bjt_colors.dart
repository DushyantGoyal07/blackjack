import 'package:flutter/material.dart';

/// Blackjack Teacher specific color palette.
/// Use these in all blackjack feature files instead of [AppColors].
class BjtColors {
  BjtColors._();

  // ── Backgrounds ──────────────────────────────────────────────────────────
  static const background = Color(0xFF0A0A0A);
  static const surfaceDark = Color(0xFF1A1A1F);
  static const surfaceElevated = Color(0xFF222228);

  // ── Brand Gradient (purple → pink/magenta) ────────────────────────────────
  static const gradientStart = Color(0xFF7B3FE4);
  static const gradientMid = Color(0xFFBB3DF0);
  static const gradientEnd = Color(0xFFE84393);

  // ── Text ─────────────────────────────────────────────────────────────────
  static const textPrimary = Color(0xFFFFFFFF);
  static const textSecondary = Color(0xFF9090A0);
  static const textMuted = Color(0xFF555566);

  // ── Accent ───────────────────────────────────────────────────────────────
  static const accentPurple = Color(0xFF9B59F5);
  static const accentPink = Color(0xFFE84393);
  static const accentGold = Color(0xFFFFB930);

  // ── Strategy Chart ───────────────────────────────────────────────────────
  static const strategyHit = Color(0xFF8B2020);
  static const strategyStand = Color(0xFF7A6B1E);
  static const strategyDouble = Color(0xFF1E4A8B);
  static const strategySplit = Color(0xFF1E7A3A);

  // ── Semantic ─────────────────────────────────────────────────────────────
  static const success = Color(0xFF2ECC71);
  static const error = Color(0xFFE74C3C);
  static const navActive = Color(0xFFE84393);
  static const borderSubtle = Color(0xFF2A2A35);

  // ── Leaderboard ──────────────────────────────────────────────────────────
  static const rankGold = Color(0xFFFFB930);
  static const rankSilver = Color(0xFFB0B8C8);
  static const rankBronze = Color(0xFFCD7F32);

  // ── Pro badge ────────────────────────────────────────────────────────────
  static const proBadgeBg = Color(0xFF3D2800);
  static const proBadgeText = Color(0xFFFFB930);

  // ── Helpers ──────────────────────────────────────────────────────────────
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [gradientStart, gradientMid, gradientEnd],
  );

  static const LinearGradient brandGradientDiag = LinearGradient(
    begin: Alignment(-1, -1),
    end: Alignment(1, 1),
    colors: [gradientStart, gradientEnd],
  );
}
