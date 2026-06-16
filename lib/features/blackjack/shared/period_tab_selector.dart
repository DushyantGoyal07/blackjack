import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../theme/bjt_colors.dart';

/// Segmented pill tab selector used in Strategy and Leaderboard screens.
class PeriodTabSelector<T> extends StatelessWidget {
  const PeriodTabSelector({
    super.key,
    required this.options,
    required this.selected,
    required this.labelOf,
    required this.onSelect,
  });

  final List<T> options;
  final T selected;
  final String Function(T) labelOf;
  final void Function(T) onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: BjtColors.surfaceDark,
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: BjtColors.borderSubtle),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: options.map((opt) {
          final isSelected = opt == selected;
          return GestureDetector(
            onTap: () => onSelect(opt),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                gradient: isSelected ? BjtColors.brandGradient : null,
                borderRadius: BorderRadius.circular(34),
              ),
              child: Text(
                labelOf(opt),
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight:
                      isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected
                      ? BjtColors.textPrimary
                      : BjtColors.textMuted,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
