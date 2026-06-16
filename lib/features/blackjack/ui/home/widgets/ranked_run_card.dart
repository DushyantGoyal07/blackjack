import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../theme/bjt_colors.dart';
import '../../../shared/pro_badge.dart';

/// Locked "Ranked Run" card — visible to non-Pro users.
class RankedRunCard extends StatelessWidget {
  const RankedRunCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: BjtColors.surfaceElevated,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: BjtColors.accentPurple.withValues(alpha: 0.4),
            width: 1.5,
            // Dashed effect via a custom painter would be ideal; border here is solid
          ),
        ),
        child: Row(
          children: [
            // Lock icon
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: BjtColors.surfaceDark,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.lock_rounded,
                color: BjtColors.textMuted,
                size: 20,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ranked Run',
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: BjtColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Pro exclusive · upgrade to unlock',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: BjtColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const ProBadge(),
          ],
        ),
      ),
    );
  }
}
