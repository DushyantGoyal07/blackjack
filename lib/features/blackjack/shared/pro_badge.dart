import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../theme/bjt_colors.dart';

/// Small "PRO" badge pill with gold text on dark background.
class ProBadge extends StatelessWidget {
  const ProBadge({super.key, this.label = 'PRO'});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: BjtColors.proBadgeBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: BjtColors.accentGold.withOpacity(0.4),
          width: 1,
        ),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: BjtColors.proBadgeText,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}
