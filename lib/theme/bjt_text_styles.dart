import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'bjt_colors.dart';

/// Typography system for the Blackjack Teacher feature set.
/// Headings/display → SpaceGrotesk. Body/labels → Inter.
class BjtTextStyles {
  BjtTextStyles._();

  // ── Display / Headings (SpaceGrotesk) ─────────────────────────────────────

  static TextStyle get headingXL => GoogleFonts.spaceGrotesk(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: BjtColors.textPrimary,
      );

  static TextStyle get headingL => GoogleFonts.spaceGrotesk(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: BjtColors.textPrimary,
      );

  static TextStyle get headingM => GoogleFonts.spaceGrotesk(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: BjtColors.textPrimary,
      );

  static TextStyle get heading28 => GoogleFonts.spaceGrotesk(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: BjtColors.textPrimary,
      );

  /// Stat number — large bold figure e.g. "1,284"
  static TextStyle get statNumber => GoogleFonts.spaceGrotesk(
        fontSize: 36,
        fontWeight: FontWeight.w700,
        color: BjtColors.textPrimary,
      );

  // ── Body / Labels (Inter) ─────────────────────────────────────────────────

  static TextStyle get body => GoogleFonts.inter(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        color: BjtColors.textSecondary,
      );

  static TextStyle get body14 => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: BjtColors.textSecondary,
      );

  static TextStyle get body16 => GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: BjtColors.textPrimary,
      );

  /// Small caps label — "TODAY", "PUZZLES", etc.
  static TextStyle get label => GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: BjtColors.textMuted,
        letterSpacing: 0.8,
      );

  static TextStyle get labelUppercase => GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: BjtColors.textMuted,
        letterSpacing: 1.2,
      );

  static TextStyle get statLabel => GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: BjtColors.textMuted,
        letterSpacing: 1.2,
      );

  static TextStyle get buttonLabel => GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: BjtColors.textPrimary,
      );
}
