import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../theme/bjt_colors.dart';

/// TODAY stats card showing puzzles, accuracy, streak and daily limit bar.
class TodayStatsCard extends StatelessWidget {
  const TodayStatsCard({
    super.key,
    required this.puzzlesPlayed,
    required this.accuracy,
    required this.streak,
    required this.dailyUsed,
    required this.dailyLimit,
  });

  final int puzzlesPlayed;
  final double accuracy;
  final int streak;
  final int dailyUsed;
  final int dailyLimit;

  @override
  Widget build(BuildContext context) {
    final pct = dailyLimit == 0 ? 0.0 : (dailyUsed / dailyLimit).clamp(0.0, 1.0);
    final accuracyPct = (accuracy * 100).round();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: BjtColors.surfaceDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: BjtColors.borderSubtle),
      ),
      child: Column(
        children: [
          // Stats row
          Row(
            children: [
              _stat('$puzzlesPlayed', 'PUZZLES', null),
              _divider(),
              _stat(
                '$accuracyPct%',
                'ACCURACY',
                accuracy > 0 ? BjtColors.accentPurple : null,
              ),
              _divider(),
              _stat('$streak 🔥', 'STREAK', null),
            ],
          ),
          const SizedBox(height: 14),
          // Daily limit
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Daily limit · $dailyUsed/$dailyLimit',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: BjtColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Container(
                        height: 6,
                        color: BjtColors.borderSubtle,
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: pct,
                          child: Container(
                            decoration: const BoxDecoration(
                              gradient: BjtColors.brandGradient,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${(pct * 100).round()}%',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: BjtColors.textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stat(String value, String label, Color? valueColor) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.spaceGrotesk(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: valueColor ?? BjtColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: BjtColors.textMuted,
              letterSpacing: 1.0,
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() {
    return Container(width: 1, height: 32, color: BjtColors.borderSubtle);
  }
}
