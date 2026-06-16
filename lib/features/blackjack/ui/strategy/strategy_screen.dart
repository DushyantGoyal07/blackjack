import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../theme/bjt_colors.dart';
import '../../../../theme/bjt_text_styles.dart';
import '../../domain/enums/action_type.dart';
import '../../providers/strategy_provider.dart';
import '../../shared/period_tab_selector.dart';
import 'widgets/strategy_table_widget.dart';

class StrategyScreen extends ConsumerWidget {
  const StrategyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeTab = ref.watch(activeStrategyTabProvider);

    return Scaffold(
      backgroundColor: BjtColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ──────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Reference', style: BjtTextStyles.labelUppercase),
                  const SizedBox(height: 4),
                  Text('Strategy chart', style: BjtTextStyles.heading28),
                  const SizedBox(height: 4),
                  Text(
                    'Basic strategy · 4-8 decks · dealer hits soft 17',
                    style: BjtTextStyles.body14,
                  ),
                  const SizedBox(height: 20),

                  // ── Tab selector ─────────────────────────────────
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: PeriodTabSelector<StrategyTableType>(
                      options: StrategyTableType.values,
                      selected: activeTab,
                      labelOf: (t) => t.label,
                      onSelect: (t) => ref
                          .read(activeStrategyTabProvider.notifier)
                          .state = t,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ── Legend ───────────────────────────────────────
                  _LegendRow(),
                  const SizedBox(height: 16),
                ],
              ),
            ),

            // ── Strategy table ───────────────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StrategyTableWidget(tableType: activeTab),
                    const SizedBox(height: 12),
                    Center(
                      child: Text(
                        'Tap any cell for the reasoning',
                        style: BjtTextStyles.label,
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

class _LegendRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const items = [
      ('H', 'Hit', BjtColors.strategyHit),
      ('S', 'Stand', BjtColors.strategyStand),
      ('D', 'Double', BjtColors.strategyDouble),
      ('P', 'Split', BjtColors.strategySplit),
    ];
    return Row(
      children: items.map((item) {
        return Padding(
          padding: const EdgeInsets.only(right: 10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: item.$3,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item.$1,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  item.$2,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.85),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
