import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../theme/bjt_colors.dart';
import '../../../domain/enums/action_type.dart';
import '../../../domain/models/puzzle_state.dart';
import '../../../logic/blackjack_strategy.dart';
import '../../../providers/puzzle_provider.dart';
import '../../../shared/gradient_button.dart';

/// Slides up from the bottom once the player has answered.
class ResultOverlay extends ConsumerWidget {
  const ResultOverlay({super.key, required this.state});

  final PuzzleState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final correct = state.wasCorrect;
    final accentColor = correct ? BjtColors.success : BjtColors.error;
    final explanation = BlackjackStrategy.getExplanation(
      state.correctAction,
      state.playerTotal,
      state.handType,
      state.dealerUpcardValue,
    );

    return AnimatedSlide(
      duration: const Duration(milliseconds: 320),
      offset: Offset.zero,
      curve: Curves.easeOutCubic,
      child: Container(
        decoration: BoxDecoration(
          color: BjtColors.surfaceDark,
          borderRadius:
              const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border.all(color: accentColor.withOpacity(0.4)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Result row ─────────────────────────────────────────
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: accentColor.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    correct
                        ? Icons.check_circle_rounded
                        : Icons.cancel_rounded,
                    color: accentColor,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        correct
                            ? 'Correct!'
                            : 'Correct was ${state.correctAction.label}',
                        style: GoogleFonts.spaceGrotesk(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: accentColor,
                        ),
                      ),
                      if (state.xpEarned > 0)
                        Text(
                          '+${state.xpEarned} XP',
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: BjtColors.accentGold,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // ── Explanation ────────────────────────────────────────
            Text(
              explanation,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: BjtColors.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),

            // ── Action button feedback row ─────────────────────────
            Row(
              children: ActionType.values.map((action) {
                Color? bg;
                if (action == state.correctAction) {
                  bg = BjtColors.success.withOpacity(0.2);
                } else if (action == state.chosenAction &&
                    !state.wasCorrect) {
                  bg = BjtColors.error.withOpacity(0.2);
                }
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: bg ?? BjtColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: action == state.correctAction
                              ? BjtColors.success.withOpacity(0.5)
                              : action == state.chosenAction &&
                                      !state.wasCorrect
                                  ? BjtColors.error.withOpacity(0.5)
                                  : BjtColors.borderSubtle,
                        ),
                      ),
                      child: Text(
                        action.label,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: action == state.correctAction
                              ? BjtColors.success
                              : action == state.chosenAction &&
                                      !state.wasCorrect
                                  ? BjtColors.error
                                  : BjtColors.textMuted,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // ── Next puzzle button ─────────────────────────────────
            GradientButton(
              label: 'Next puzzle ›',
              onTap: () =>
                  ref.read(puzzleProvider.notifier).nextPuzzle(),
            ),
          ],
        ),
      ),
    );
  }
}
