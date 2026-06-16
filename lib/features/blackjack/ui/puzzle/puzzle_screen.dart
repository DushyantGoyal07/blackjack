import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../theme/bjt_colors.dart';
import '../../../../routing/routes.dart';
import '../../../../theme/bjt_text_styles.dart';
import '../../../../features/common/providers/connectivity_provider.dart';
import '../../domain/enums/action_type.dart';
import '../../domain/models/puzzle_state.dart';
import '../../domain/models/puzzle_toast_event.dart';
import '../../providers/puzzle_provider.dart';
import '../../shared/card_widget.dart';
import '../../shared/gradient_button.dart';
import 'widgets/puzzle_toast.dart';
import 'widgets/result_overlay.dart';

class PuzzleScreen extends ConsumerStatefulWidget {
  const PuzzleScreen({super.key});

  @override
  ConsumerState<PuzzleScreen> createState() => _PuzzleScreenState();
}

class _PuzzleScreenState extends ConsumerState<PuzzleScreen> {
  PuzzleToastEvent? _currentToast;

  @override
  Widget build(BuildContext context) {
    // Listen for toast events
    ref.listen<PuzzleToastEvent?>(puzzleToastProvider, (previous, next) {
      if (next != null && mounted) {
        setState(() => _currentToast = next);
        // Clear the provider so future events can fire
        ref.read(puzzleToastProvider.notifier).state = null;
      }
    });

    final asyncState = ref.watch(puzzleProvider);
    final isOffline = ref.watch(isOfflineNotifierProvider);

    return Scaffold(
      backgroundColor: BjtColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            asyncState.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (e, _) => _limitView(e.toString()),
              data: (state) => _PuzzleContent(state: state, isOffline: isOffline),
            ),

            // ── Toast (top of stack, slides from top) ──────────────────────
            if (_currentToast != null)
              Positioned(
                top: 16,
                left: 0,
                right: 0,
                child: PuzzleToast(
                  event: _currentToast!,
                  onDismissed: () {
                    if (mounted) setState(() => _currentToast = null);
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _limitView(String errorCode) {
    if (errorCode == 'guest_limit') {
      return _GuestLimitView();
    }
    return _LimitReachedView();
  }
}

// ── Main puzzle content ────────────────────────────────────────────────────

class _PuzzleContent extends ConsumerWidget {
  const _PuzzleContent({required this.state, required this.isOffline});
  final PuzzleState state;
  final bool isOffline;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Stack(
      children: [
        Column(
          children: [
            // ── HUD bar ─────────────────────────────────────────
            _HudBar(state: state, isOffline: isOffline),
            const SizedBox(height: 24),

            // ── Dealer Shows ────────────────────────────────────
            Text('DEALER SHOWS', style: BjtTextStyles.labelUppercase),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CardWidget(
                  card: state.dealerUpcard,
                  width: 80,
                  height: 108,
                  fontSize: 22,
                ),
                const SizedBox(width: 12),
                const CardWidget(
                  isFaceDown: true,
                  width: 80,
                  height: 108,
                ),
              ],
            ),
            const SizedBox(height: 28),

            // ── Your Hand ───────────────────────────────────────
            Text('YOUR HAND', style: BjtTextStyles.labelUppercase),
            const SizedBox(height: 12),
            SizedBox(
              height: 130,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    left: MediaQuery.of(context).size.width / 2 - 80,
                    child: Transform.rotate(
                      angle: -0.08,
                      child: CardWidget(
                        card: state.playerCards[0],
                        width: 88,
                        height: 120,
                        fontSize: 24,
                      ),
                    ),
                  ),
                  Positioned(
                    left: MediaQuery.of(context).size.width / 2 - 20,
                    child: Transform.rotate(
                      angle: 0.08,
                      child: CardWidget(
                        card: state.playerCards[1],
                        width: 88,
                        height: 120,
                        fontSize: 24,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Hand label ──────────────────────────────────────
            Text(
              state.handLabel,
              style: GoogleFonts.spaceGrotesk(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: BjtColors.textPrimary,
              ),
            ),
            Text(
              'vs dealer ${state.dealerUpcard.displayValue}',
              style: BjtTextStyles.body14,
            ),
            const Spacer(),

            // ── Action buttons ──────────────────────────────────
            if (!state.isAnswered) _ActionButtons(state: state),
            const SizedBox(height: 24),
          ],
        ),

        // ── Result overlay ────────────────────────────────────────
        if (state.isAnswered)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: ResultOverlay(state: state),
          ),
      ],
    );
  }
}

// ── HUD Bar ────────────────────────────────────────────────────────────────

class _HudBar extends StatelessWidget {
  const _HudBar({required this.state, required this.isOffline});
  final PuzzleState state;
  final bool isOffline;

  @override
  Widget build(BuildContext context) {
    final acc = state.totalCount == 0
        ? '—%'
        : '${(state.accuracy * 100).round()}%';
    final accColor = state.totalCount > 0 && state.accuracy < 0.7
        ? BjtColors.error
        : BjtColors.textPrimary;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Row(
        children: [
          // Exit button
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: BjtColors.surfaceElevated,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.close_rounded,
                  color: BjtColors.textSecondary, size: 20),
            ),
          ),
          const SizedBox(width: 10),
          // Streak chip
          _Chip(
            icon: Icons.bolt_rounded,
            iconColor: BjtColors.accentGold,
            label: '${state.sessionStreak} → 3',
          ),
          const SizedBox(width: 8),
          // Correct chip
          _Chip(label: '${state.correctCount}/${state.totalCount}'),
          const SizedBox(width: 8),
          // Accuracy chip
          _Chip(label: acc, labelColor: accColor),

          // Offline indicator — replaces level chip when offline
          if (isOffline) ...[
            const SizedBox(width: 8),
            _Chip(
              icon: Icons.wifi_off_rounded,
              iconColor: BjtColors.textMuted,
              label: 'Offline',
              labelColor: BjtColors.textMuted,
            ),
          ],
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({this.icon, this.iconColor, required this.label, this.labelColor});
  final IconData? icon;
  final Color? iconColor;
  final String label;
  final Color? labelColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: BjtColors.surfaceElevated,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: iconColor ?? BjtColors.textPrimary),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: labelColor ?? BjtColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Action buttons ─────────────────────────────────────────────────────────

class _ActionButtons extends ConsumerWidget {
  const _ActionButtons({required this.state});
  final PuzzleState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: ActionType.values.map((action) {
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: _ActionButton(
                action: action,
                onTap: () =>
                    ref.read(puzzleProvider.notifier).submitAnswer(action),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({required this.action, required this.onTap});
  final ActionType action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 72,
        decoration: BoxDecoration(
          color: BjtColors.surfaceElevated,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: BjtColors.borderSubtle),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              action.label,
              style: GoogleFonts.spaceGrotesk(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: BjtColors.textPrimary,
              ),
            ),
            Container(
              margin: const EdgeInsets.only(top: 4),
              padding:
                  const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: BjtColors.borderSubtle,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                '[${action.shortcut}]',
                style: GoogleFonts.inter(
                  fontSize: 10,
                  color: BjtColors.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Guest limit view ────────────────────────────────────────────────────────

class _GuestLimitView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🃏', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 20),
          Text(
            'Free Preview Complete',
            style: GoogleFonts.spaceGrotesk(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: BjtColors.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            'You\'ve played 3 rounds as a guest.\nCreate a free account to keep going — no credit card needed.',
            style: BjtTextStyles.body,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          GradientButton(
            label: 'Create free account',
            onTap: () {
              context.pop();
              context.push(BjtRoutes.welcome);
            },
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => context.pop(),
            child: Text('Back to home',
                style: BjtTextStyles.body14
                    .copyWith(color: BjtColors.textMuted)),
          ),
        ],
      ),
    );
  }
}

// ── Free-tier daily limit view ──────────────────────────────────────────────

class _LimitReachedView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🃏', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 20),
          Text(
            'Daily Limit Reached',
            style: GoogleFonts.spaceGrotesk(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: BjtColors.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            'Upgrade to Pro for unlimited puzzles.',
            style: BjtTextStyles.body,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          GradientButton(
            label: 'Upgrade to Pro ›',
            onTap: () {
              context.pop();
              context.push('/upgrade');
            },
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => context.pop(),
            child: Text('Back to home',
                style: BjtTextStyles.body14
                    .copyWith(color: BjtColors.textMuted)),
          ),
        ],
      ),
    );
  }
}
