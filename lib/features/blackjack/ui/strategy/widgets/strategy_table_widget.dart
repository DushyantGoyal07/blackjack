import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../theme/bjt_colors.dart';
import '../../../../../theme/bjt_text_styles.dart';
import '../../../domain/enums/action_type.dart';
import '../../../logic/blackjack_strategy.dart';

/// Full scrollable strategy grid for Hard / Soft / Pairs tables.
class StrategyTableWidget extends StatelessWidget {
  const StrategyTableWidget({
    super.key,
    required this.tableType,
  });

  final StrategyTableType tableType;

  // ── Data ───────────────────────────────────────────────────────────────────

  static const _dealerHeaders = ['2', '3', '4', '5', '6', '7', '8', '9', '10', 'A'];

  static const _hardRows = <String, List<String>>{
    '17+': ['S','S','S','S','S','S','S','S','S','S'],
    '16':  ['S','S','S','S','S','H','H','H','H','H'],
    '15':  ['S','S','S','S','S','H','H','H','H','H'],
    '14':  ['S','S','S','S','S','H','H','H','H','H'],
    '13':  ['S','S','S','S','S','H','H','H','H','H'],
    '12':  ['H','H','S','S','S','H','H','H','H','H'],
    '11':  ['D','D','D','D','D','D','D','D','D','D'],
    '10':  ['D','D','D','D','D','D','D','D','H','H'],
    '9':   ['H','D','D','D','D','H','H','H','H','H'],
    '8':   ['H','H','H','H','H','H','H','H','H','H'],
  };

  static const _softRows = <String, List<String>>{
    'A+9': ['S','S','S','S','S','S','S','S','S','S'],
    'A+8': ['S','S','S','S','D','S','S','S','S','S'],
    'A+7': ['D','D','D','D','D','S','S','H','H','H'],
    'A+6': ['H','D','D','D','D','H','H','H','H','H'],
    'A+5': ['H','H','D','D','D','H','H','H','H','H'],
    'A+4': ['H','H','D','D','D','H','H','H','H','H'],
    'A+3': ['H','H','H','D','D','H','H','H','H','H'],
    'A+2': ['H','H','H','D','D','H','H','H','H','H'],
  };

  static const _pairRows = <String, List<String>>{
    'A-A':   ['P','P','P','P','P','P','P','P','P','P'],
    '10-10': ['S','S','S','S','S','S','S','S','S','S'],
    '9-9':   ['P','P','P','P','P','S','P','P','S','S'],
    '8-8':   ['P','P','P','P','P','P','P','P','P','P'],
    '7-7':   ['P','P','P','P','P','P','H','H','H','H'],
    '6-6':   ['P','P','P','P','P','H','H','H','H','H'],
    '5-5':   ['D','D','D','D','D','D','D','D','H','H'],
    '4-4':   ['H','H','H','P','P','H','H','H','H','H'],
    '3-3':   ['P','P','P','P','P','P','H','H','H','H'],
    '2-2':   ['P','P','P','P','P','P','H','H','H','H'],
  };

  Map<String, List<String>> get _activeRows {
    switch (tableType) {
      case StrategyTableType.hard:
        return _hardRows;
      case StrategyTableType.soft:
        return _softRows;
      case StrategyTableType.pairs:
        return _pairRows;
    }
  }

  Color _cellColor(String action) {
    switch (action) {
      case 'H': return BjtColors.strategyHit;
      case 'S': return BjtColors.strategyStand;
      case 'D': return BjtColors.strategyDouble;
      case 'P': return BjtColors.strategySplit;
      default:  return BjtColors.surfaceDark;
    }
  }

  ActionType _actionType(String s) {
    switch (s) {
      case 'H': return ActionType.hit;
      case 'S': return ActionType.stand;
      case 'D': return ActionType.double;
      case 'P': return ActionType.split;
      default:  return ActionType.hit;
    }
  }

  void _showExplanation(
    BuildContext context,
    String rowLabel,
    String dealerLabel,
    String action,
  ) {
    final dealerVal = dealerLabel == 'A' ? 11 : int.parse(dealerLabel);
    // Derive player total and hand type from rowLabel
    int playerTotal = 8;
    HandType handType = HandType.hard;
    if (rowLabel.startsWith('A+')) {
      handType = HandType.soft;
      playerTotal = int.tryParse(rowLabel.substring(2)) ?? 2;
    } else if (rowLabel.contains('-')) {
      handType = HandType.pair;
      final pv = rowLabel.split('-').first;
      playerTotal = pv == 'A' ? 11 : (int.tryParse(pv) ?? 10);
    } else {
      playerTotal = rowLabel == '17+' ? 17 : (int.tryParse(rowLabel) ?? 8);
    }

    final explanation = BlackjackStrategy.getExplanation(
      _actionType(action),
      playerTotal,
      handType,
      dealerVal,
    );

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: BjtColors.surfaceDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _cellColor(action),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text(action,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 20,
                        )),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$rowLabel vs dealer $dealerLabel',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: BjtColors.textPrimary,
                      ),
                    ),
                    Text(
                      _actionLabel(action),
                      style: BjtTextStyles.body14,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              explanation,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: BjtColors.textSecondary,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  String _actionLabel(String a) {
    switch (a) {
      case 'H': return 'Hit';
      case 'S': return 'Stand';
      case 'D': return 'Double Down';
      case 'P': return 'Split';
      default:  return a;
    }
  }

  @override
  Widget build(BuildContext context) {
    const cellW = 44.0;
    const cellH = 38.0;
    const rowLabelW = 52.0;
    final rows = _activeRows;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Dealer header row ──────────────────────────────────────
          Row(
            children: [
              SizedBox(width: rowLabelW),
              ..._dealerHeaders.map(
                (h) => SizedBox(
                  width: cellW,
                  height: 32,
                  child: Center(
                    child: Text(
                      h,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: BjtColors.textMuted,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          // ── Data rows ─────────────────────────────────────────────
          ...rows.entries.map((entry) {
            return Row(
              children: [
                SizedBox(
                  width: rowLabelW,
                  height: cellH,
                  child: Center(
                    child: Text(
                      entry.key,
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: BjtColors.textSecondary,
                      ),
                    ),
                  ),
                ),
                ...entry.value.asMap().entries.map((cellEntry) {
                  final colIdx = cellEntry.key;
                  final action = cellEntry.value;
                  return GestureDetector(
                    onTap: () => _showExplanation(
                      context,
                      entry.key,
                      _dealerHeaders[colIdx],
                      action,
                    ),
                    child: Container(
                      width: cellW,
                      height: cellH,
                      margin: const EdgeInsets.all(1.5),
                      decoration: BoxDecoration(
                        color: _cellColor(action),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Center(
                        child: Text(
                          action,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ],
            );
          }),
        ],
      ),
    );
  }
}
