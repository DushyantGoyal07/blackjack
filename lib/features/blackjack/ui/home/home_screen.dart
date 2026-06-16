import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../routing/routes.dart';
import '../../../../theme/bjt_colors.dart';
import '../../../../theme/bjt_text_styles.dart';
import '../../providers/user_provider.dart';
import '../../shared/glassmorphism_card.dart';
import '../../shared/gradient_avatar.dart';
import '../../shared/gradient_button.dart';
import 'widgets/daily_drill_banner.dart';
import 'widgets/quick_nav_tile.dart';
import 'widgets/ranked_run_card.dart';
import 'widgets/today_stats_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentBjtUserProvider);
    final dailyAsync = ref.watch(dailyUsedProvider);
    final streakAsync = ref.watch(streakProvider);
    final firstName = user?.name.split(' ').first ?? 'Guest';
    final initials = user?.initials ?? '?';
    final today = DateFormat('EEEE, MMM d').format(DateTime.now());
    final dailyUsed = dailyAsync.valueOrNull ?? 0;
    final streak = streakAsync.valueOrNull ?? 0;
    const dailyLimit = 30;

    return Scaffold(
      backgroundColor: BjtColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          children: [
            const SizedBox(height: 20),
            // ── Header ────────────────────────────────────────────────
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(today,
                          style: BjtTextStyles.body14
                              .copyWith(color: BjtColors.textSecondary)),
                      const SizedBox(height: 4),
                      RichText(
                        text: TextSpan(
                          style: GoogleFonts.spaceGrotesk(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: BjtColors.textPrimary,
                          ),
                          children: [
                            const TextSpan(text: "Let's train, "),
                            TextSpan(
                              text: firstName,
                              style: const TextStyle(
                                  color: BjtColors.accentPurple),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => context.push(BjtRoutes.profile),
                  child: GradientAvatar(
                    initials: initials,
                    radius: 24,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // ── Daily Drill Banner ────────────────────────────────────
            DailyDrillBanner(onTap: () => context.push(BjtRoutes.puzzle)),
            const SizedBox(height: 16),

            // ── Ranked Run (locked) ───────────────────────────────────
            RankedRunCard(onTap: () => context.push(BjtRoutes.upgrade)),
            const SizedBox(height: 24),

            // ── TODAY label ───────────────────────────────────────────
            Text('TODAY', style: BjtTextStyles.labelUppercase),
            const SizedBox(height: 10),

            // ── Stats card ────────────────────────────────────────────
            TodayStatsCard(
              puzzlesPlayed: dailyUsed,
              accuracy: dailyUsed == 0 ? 0 : 0.87,
              streak: streak,
              dailyUsed: dailyUsed,
              dailyLimit: dailyLimit,
            ),
            const SizedBox(height: 16),

            // ── Go Unlimited banner ───────────────────────────────────
            GestureDetector(
              onTap: () => context.push(BjtRoutes.upgrade),
              child: GlassmorphismCard(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 14),
                borderColor: BjtColors.accentPurple.withOpacity(0.4),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        gradient: BjtColors.brandGradient,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.all_inclusive_rounded,
                          color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Go unlimited with Pro',
                              style: GoogleFonts.spaceGrotesk(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: BjtColors.textPrimary,
                              )),
                          Text('Ranked · leaderboard · 1000s of puzzles',
                              style: BjtTextStyles.body14),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded,
                        color: BjtColors.textMuted),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // ── Quick Nav ─────────────────────────────────────────────
            Text('QUICK ACTIONS', style: BjtTextStyles.labelUppercase),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: QuickNavTile(
                    icon: Icons.emoji_events_rounded,
                    title: 'Leaderboard',
                    subtitle: 'Pro to compete',
                    iconColor: BjtColors.accentGold,
                    onTap: () => context.go(BjtRoutes.ranks),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: QuickNavTile(
                    icon: Icons.grid_view_rounded,
                    title: 'Strategy Chart',
                    subtitle: 'H17 · reference',
                    iconColor: BjtColors.accentPurple,
                    onTap: () => context.go(BjtRoutes.strategy),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // ── Play now CTA ──────────────────────────────────────────
            GradientButton(
              label: 'Play now ›',
              onTap: () => context.push(BjtRoutes.puzzle),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
