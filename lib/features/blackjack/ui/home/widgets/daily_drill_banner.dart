import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../theme/bjt_colors.dart';
import '../../../shared/card_widget.dart';
import '../../../domain/models/card_model.dart';

/// The main "Daily Drill" banner on the Home screen.
class DailyDrillBanner extends StatelessWidget {
  const DailyDrillBanner({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 140,
        decoration: BoxDecoration(
          gradient: BjtColors.brandGradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: BjtColors.gradientEnd.withOpacity(0.3),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Left content
            Positioned(
              left: 20,
              top: 0,
              bottom: 0,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'DAILY DRILL',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withOpacity(0.85),
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Play Puzzle',
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '~3 min ›',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ),
            // Right — overlapping cards
            Positioned(
              right: 16,
              top: 0,
              bottom: 0,
              child: SizedBox(
                width: 110,
                child: Stack(
                  alignment: Alignment.centerRight,
                  children: [
                    Positioned(
                      right: 0,
                      child: Transform.rotate(
                        angle: -0.18,
                        child: CardWidget(
                          card: const CardModel(
                            faceValue: 13,
                            suit: Suit.diamonds,
                          ),
                          width: 65,
                          height: 88,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    Positioned(
                      right: 36,
                      child: Transform.rotate(
                        angle: 0.12,
                        child: const CardWidget(
                          isFaceDown: false,
                          card: CardModel(
                            faceValue: 14,
                            suit: Suit.spades,
                          ),
                          width: 65,
                          height: 88,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
