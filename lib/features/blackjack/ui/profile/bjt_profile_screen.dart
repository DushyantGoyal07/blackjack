import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../routing/routes.dart';
import '../../../../theme/bjt_colors.dart';
import '../../../../theme/bjt_text_styles.dart';
import '../../../../features/common/providers/connectivity_provider.dart';
import '../../domain/enums/action_type.dart';
import '../../domain/models/achievement.dart';
import '../../domain/models/bjt_user.dart';
import '../../providers/user_provider.dart';
import '../../shared/glassmorphism_card.dart';
import '../../shared/gradient_avatar.dart';
import '../../shared/gradient_button.dart';
import '../../shared/pro_badge.dart';

class BjtProfileScreen extends ConsumerWidget {
  const BjtProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tier = ref.watch(userTierProvider);
    final user = ref.watch(currentBjtUserProvider);
    final isOffline = ref.watch(isOfflineNotifierProvider);

    return Scaffold(
      backgroundColor: BjtColors.background,
      body: SafeArea(
        child: tier == UserTier.guest
            ? _GuestState(onSignUp: () => context.push(BjtRoutes.welcome))
            : _LoggedInState(user: user!, tier: tier, isOffline: isOffline),
      ),
    );
  }
}

// ── Guest State ────────────────────────────────────────────────────────────

class _GuestState extends StatelessWidget {
  const _GuestState({required this.onSignUp});
  final VoidCallback onSignUp;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: GlassmorphismCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  gradient: BjtColors.brandGradient,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(Icons.person_outline_rounded,
                    color: Colors.white, size: 40),
              ),
              const SizedBox(height: 16),
              Text('Playing as Guest', style: BjtTextStyles.headingL),
              const SizedBox(height: 8),
              Text(
                'Sign up to track stats, earn achievements, and unlock 30 puzzles a day.',
                style: BjtTextStyles.body,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              GradientButton(label: 'Create free account', onTap: onSignUp),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Logged-In State ────────────────────────────────────────────────────────

class _LoggedInState extends StatelessWidget {
  const _LoggedInState({
    required this.user,
    required this.tier,
    required this.isOffline,
  });
  final BjtUser user;
  final UserTier tier;
  final bool isOffline;

  @override
  Widget build(BuildContext context) {
    final isPro = tier == UserTier.pro;

    // ── Offline: show only name + handle ──────────────────────────────
    if (isOffline) {
      return ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          const SizedBox(height: 20),
          Row(
            children: [
              GradientAvatar(initials: user.initials, radius: 32),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _PillBadge(
                          label: 'OFFLINE',
                          bg: BjtColors.surfaceElevated,
                          textColor: BjtColors.textMuted,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      user.name,
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: BjtColors.textPrimary,
                      ),
                    ),
                    Text('@${user.username}', style: BjtTextStyles.body14),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: BjtColors.surfaceDark,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: BjtColors.borderSubtle),
            ),
            child: Row(
              children: [
                const Icon(Icons.wifi_off_rounded,
                    color: BjtColors.textMuted, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Stats, achievements, and leaderboard are unavailable offline.',
                    style: BjtTextStyles.body14,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
        ],
      );
    }

    // ── Online: full profile ──────────────────────────────────────────
    final achievements = AchievementData.all;
    final freeAch = achievements.where((a) => !a.isPro).toList();
    final proAch = achievements.where((a) => a.isPro).toList();

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      children: [
        const SizedBox(height: 20),

        // ── Header ──────────────────────────────────────────────
        Row(
          children: [
            GradientAvatar(initials: user.initials, radius: 32),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (isPro) ...[
                        _PillBadge(
                          label: '#${user.weeklyRank} · WEEKLY',
                          bg: BjtColors.accentPurple.withOpacity(0.2),
                          textColor: BjtColors.accentPurple,
                        ),
                        const SizedBox(width: 6),
                        const ProBadge(),
                      ] else ...[
                        _PillBadge(
                          label: 'FREE TIER',
                          bg: BjtColors.surfaceElevated,
                          textColor: BjtColors.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        _PillBadge(
                          label: 'LOGGED IN',
                          bg: BjtColors.success.withOpacity(0.15),
                          textColor: BjtColors.success,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(user.name,
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: BjtColors.textPrimary,
                      )),
                  Text('@${user.username}',
                      style: BjtTextStyles.body14),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // ── XP bar ──────────────────────────────────────────────
        _XpBar(user: user),
        const SizedBox(height: 20),

        // ── Stats row ────────────────────────────────────────────
        _StatsRow(user: user),
        const SizedBox(height: 24),

        // ── Achievements ─────────────────────────────────────────
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('ACHIEVEMENTS', style: BjtTextStyles.labelUppercase),
            Text(
              '${freeAch.where((a) => a.isUnlocked).length}/${freeAch.length}',
              style: BjtTextStyles.label,
            ),
          ],
        ),
        const SizedBox(height: 10),
        _AchievementGrid(achievements: freeAch, isPro: false, userIsPro: isPro),
        const SizedBox(height: 24),

        // ── Pro Achievements ─────────────────────────────────────
        Row(
          children: [
            Text('PRO ACHIEVEMENTS', style: BjtTextStyles.labelUppercase),
            const SizedBox(width: 8),
            const ProBadge(),
            const Spacer(),
            Text(
              isPro ? 'Unlocked' : 'Locked',
              style: BjtTextStyles.label.copyWith(
                color: isPro ? BjtColors.success : BjtColors.textMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _AchievementGrid(achievements: proAch, isPro: true, userIsPro: isPro),
        const SizedBox(height: 24),

        // ── Upgrade banner (free only) ───────────────────────────
        if (!isPro) ...[
          GestureDetector(
            onTap: () => context.push(BjtRoutes.upgrade),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: BjtColors.surfaceDark,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: BjtColors.accentPurple.withOpacity(0.4),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: BjtColors.brandGradient,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.auto_awesome_rounded,
                        color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Upgrade to Pro',
                            style: GoogleFonts.spaceGrotesk(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: BjtColors.textPrimary,
                            )),
                        Text('Ranked · leaderboard · Pro achievements',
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
          const SizedBox(height: 16),
        ],

        GradientButton(
          label: 'Play now ›',
          onTap: () => context.push(BjtRoutes.puzzle),
        ),
        const SizedBox(height: 32),
      ],
    );
  }
}


// ── XP Bar ─────────────────────────────────────────────────────────────────

class _XpBar extends StatelessWidget {
  const _XpBar({required this.user});
  final BjtUser user;

  @override
  Widget build(BuildContext context) {
    final progress = user.xp / user.xpForNextLevel;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Level ${user.level} · ${user.levelTitle}',
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: BjtColors.textPrimary,
              ),
            ),
            Text(
              '${user.xp} / ${user.xpForNextLevel} XP',
              style: BjtTextStyles.body14,
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Container(
            height: 8,
            color: BjtColors.borderSubtle,
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: progress.clamp(0.0, 1.0),
              child: Container(
                decoration: const BoxDecoration(
                  gradient: BjtColors.brandGradient,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Stats Row ──────────────────────────────────────────────────────────────

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.user});
  final BjtUser user;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _StatCard(value: '${user.totalPuzzles}', label: 'PUZZLES'),
        const SizedBox(width: 8),
        _StatCard(
          value: '${user.accuracyPct}%',
          label: 'ACCURACY',
          valueColor: BjtColors.accentPurple,
        ),
        const SizedBox(width: 8),
        _StatCard(value: '${user.bestStreak}', label: 'BEST STREAK'),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.value, required this.label, this.valueColor});
  final String value;
  final String label;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: BjtColors.surfaceDark,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: BjtColors.borderSubtle),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: GoogleFonts.spaceGrotesk(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: valueColor ?? BjtColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: BjtTextStyles.statLabel,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Achievement Grid ───────────────────────────────────────────────────────

class _AchievementGrid extends StatelessWidget {
  const _AchievementGrid({
    required this.achievements,
    required this.isPro,
    required this.userIsPro,
  });

  final List<Achievement> achievements;
  final bool isPro;
  final bool userIsPro;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.6,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: achievements.length,
      itemBuilder: (_, i) {
        final ach = achievements[i];
        final isLocked = !ach.isUnlocked;
        final showProLock = isPro && !userIsPro;

        return Stack(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: ach.isUnlocked ? BjtColors.brandGradientDiag : null,
                color: ach.isUnlocked ? null : BjtColors.surfaceElevated,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: ach.isUnlocked
                      ? Colors.transparent
                      : BjtColors.borderSubtle,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        isLocked ? '🔒' : ach.emoji,
                        style: const TextStyle(fontSize: 20),
                      ),
                      const Spacer(),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ach.label,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isLocked
                              ? BjtColors.textMuted
                              : BjtColors.textPrimary,
                        ),
                      ),
                      if (ach.hasProgress && !showProLock) ...[
                        const SizedBox(height: 4),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: Container(
                            height: 4,
                            color: BjtColors.borderSubtle,
                            child: FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: ach.progressFraction,
                              child: Container(
                                decoration: const BoxDecoration(
                                  gradient: BjtColors.brandGradient,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            if (showProLock)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.65),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: BjtColors.proBadgeBg,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: BjtColors.accentGold.withOpacity(0.3)),
                      ),
                      child: Text(
                        'Unlock with Pro',
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: BjtColors.proBadgeText,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

// ── Pill badge ─────────────────────────────────────────────────────────────

class _PillBadge extends StatelessWidget {
  const _PillBadge({
    required this.label,
    required this.bg,
    required this.textColor,
  });

  final String label;
  final Color bg;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: textColor,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
