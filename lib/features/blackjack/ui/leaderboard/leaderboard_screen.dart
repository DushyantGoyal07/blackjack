import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../routing/routes.dart';
import '../../../../theme/bjt_colors.dart';
import '../../../../theme/bjt_text_styles.dart';
import '../../../../features/common/providers/connectivity_provider.dart';
import '../../domain/enums/action_type.dart';
import '../../domain/models/leaderboard_entry.dart';
import '../../providers/leaderboard_provider.dart';
import '../../providers/user_provider.dart';
import '../../shared/glassmorphism_card.dart';
import '../../shared/gradient_avatar.dart';
import '../../shared/gradient_button.dart';
import '../../shared/period_tab_selector.dart';

class LeaderboardScreen extends ConsumerWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tier = ref.watch(userTierProvider);
    final isOffline = ref.watch(isOfflineNotifierProvider);

    // Offline gate — takes priority over guest gate
    if (isOffline) {
      return const _OfflineGate();
    }

    if (tier == UserTier.guest) {
      return const _GuestGate();
    }

    final period = ref.watch(leaderboardPeriodProvider);
    final leaderboardAsync = ref.watch(leaderboardProvider(period));

    return Scaffold(
      backgroundColor: BjtColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ──────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Compete', style: BjtTextStyles.labelUppercase),
                  const SizedBox(height: 4),
                  Text('Leaderboard', style: BjtTextStyles.heading28),
                  const SizedBox(height: 16),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: PeriodTabSelector<LeaderboardPeriod>(
                      options: LeaderboardPeriod.values,
                      selected: period,
                      labelOf: (p) => p.label,
                      onSelect: (p) =>
                          ref.read(leaderboardPeriodProvider.notifier).state = p,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── List ────────────────────────────────────────────
            Expanded(
              child: leaderboardAsync.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (_, __) =>
                    const Center(child: Text('Failed to load')),
                data: (entries) => _LeaderboardList(entries: entries),
              ),
            ),

            // ── Your rank banner ─────────────────────────────────
            _YourRankBanner(rank: 7, username: 'marcus', score: 76420, rankChange: 3),
          ],
        ),
      ),
    );
  }
}

// ── Guest gate ─────────────────────────────────────────────────────────────

class _GuestGate extends StatelessWidget {
  const _GuestGate();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BjtColors.background,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: GlassmorphismCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('🏆', style: TextStyle(fontSize: 56)),
                const SizedBox(height: 16),
                Text('Leaderboard', style: BjtTextStyles.headingL),
                const SizedBox(height: 8),
                Text(
                  'Sign up to see the global rankings.',
                  style: BjtTextStyles.body,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                GradientButton(
                  label: 'Create free account',
                  onTap: () => context.push(BjtRoutes.welcome),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Full list ──────────────────────────────────────────────────────────────

class _LeaderboardList extends StatelessWidget {
  const _LeaderboardList({required this.entries});
  final List<LeaderboardEntry> entries;

  @override
  Widget build(BuildContext context) {
    final top3 = entries.take(3).toList();
    final rest = entries.skip(3).toList();

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      children: [
        // Podium
        _Podium(top3: top3),
        const SizedBox(height: 20),
        // Rank rows 4+
        ...rest.map((e) => _LeaderboardRow(entry: e)),
        const SizedBox(height: 100),
      ],
    );
  }
}

// ── Podium ─────────────────────────────────────────────────────────────────

class _Podium extends StatelessWidget {
  const _Podium({required this.top3});
  final List<LeaderboardEntry> top3;

  @override
  Widget build(BuildContext context) {
    if (top3.length < 3) return const SizedBox.shrink();
    return SizedBox(
      height: 180,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // #2
          Expanded(child: _PodiumCard(entry: top3[1], height: 140)),
          const SizedBox(width: 8),
          // #1 elevated
          Expanded(child: _PodiumCard(entry: top3[0], height: 180)),
          const SizedBox(width: 8),
          // #3
          Expanded(child: _PodiumCard(entry: top3[2], height: 130)),
        ],
      ),
    );
  }
}

class _PodiumCard extends StatelessWidget {
  const _PodiumCard({required this.entry, required this.height});
  final LeaderboardEntry entry;
  final double height;

  Color get _rankColor {
    switch (entry.rank) {
      case 1: return BjtColors.rankGold;
      case 2: return BjtColors.rankSilver;
      case 3: return BjtColors.rankBronze;
      default: return BjtColors.textMuted;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        decoration: BoxDecoration(
          color: entry.rank == 1
              ? _rankColor.withOpacity(0.15)
              : BjtColors.surfaceDark,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _rankColor.withOpacity(0.4)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (entry.rank == 1)
              const Text('👑', style: TextStyle(fontSize: 20)),
            GradientAvatar(
              initials: entry.initials,
              radius: entry.rank == 1 ? 26 : 22,
              useGradient: entry.rank == 1,
              flatColor: entry.avatarColor ?? BjtColors.surfaceElevated,
            ),
            const SizedBox(height: 6),
            Text(
              '${entry.rank}',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: _rankColor,
              ),
            ),
            Text(
              entry.username,
              style: GoogleFonts.inter(
                fontSize: 10,
                color: BjtColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
            Text(
              entry.formattedScore,
              style: GoogleFonts.inter(
                fontSize: 9,
                color: BjtColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Leaderboard row ────────────────────────────────────────────────────────

class _LeaderboardRow extends StatelessWidget {
  const _LeaderboardRow({required this.entry});
  final LeaderboardEntry entry;

  @override
  Widget build(BuildContext context) {
    final isCurrentUser = entry.isCurrentUser;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        gradient: isCurrentUser ? BjtColors.brandGradientDiag : null,
        color: isCurrentUser ? null : BjtColors.surfaceDark,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isCurrentUser
              ? Colors.transparent
              : BjtColors.borderSubtle,
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            child: Text(
              '${entry.rank}',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: BjtColors.textSecondary,
              ),
            ),
          ),
          GradientAvatar(
            initials: entry.initials,
            radius: 18,
            useGradient: isCurrentUser,
            flatColor: entry.avatarColor ?? BjtColors.surfaceElevated,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '${entry.username} ${entry.flag ?? ''}',
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: BjtColors.textPrimary,
              ),
            ),
          ),
          Text(
            entry.formattedScore,
            style: GoogleFonts.spaceGrotesk(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: BjtColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Your rank banner ───────────────────────────────────────────────────────

class _YourRankBanner extends StatelessWidget {
  const _YourRankBanner({
    required this.rank,
    required this.username,
    required this.score,
    required this.rankChange,
  });

  final int rank;
  final String username;
  final int score;
  final int rankChange;

  @override
  Widget build(BuildContext context) {
    final isUp = rankChange > 0;
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: BjtColors.surfaceDark,
        borderRadius: BorderRadius.circular(50),
        border: Border.all(color: BjtColors.accentPurple.withOpacity(0.5)),
      ),
      child: Row(
        children: [
          Text(
            '#$rank',
            style: GoogleFonts.spaceGrotesk(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: BjtColors.textPrimary,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '$username · ${(score / 1000).toStringAsFixed(1)}k pts',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: BjtColors.textSecondary,
            ),
          ),
          const Spacer(),
          Icon(
            isUp ? Icons.arrow_drop_up_rounded : Icons.arrow_drop_down_rounded,
            color: isUp ? BjtColors.success : BjtColors.error,
            size: 22,
          ),
          Text(
            '$rankChange',
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: isUp ? BjtColors.success : BjtColors.error,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Offline gate ───────────────────────────────────────────────────────────

class _OfflineGate extends StatelessWidget {
  const _OfflineGate();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BjtColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.wifi_off_rounded, size: 64, color: BjtColors.textMuted),
              const SizedBox(height: 20),
              Text(
                'No Connection',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: BjtColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'The leaderboard is unavailable while offline.\nCheck your connection to see how you stack up.',
                style: BjtTextStyles.body,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              GradientButton(
                label: 'Back to home',
                onTap: () => context.go(BjtRoutes.home),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
