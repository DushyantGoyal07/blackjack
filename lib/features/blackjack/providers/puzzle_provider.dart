import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/local/bjt_local_storage.dart';
import '../domain/enums/action_type.dart';
import '../domain/models/achievement.dart';
import '../domain/models/puzzle_state.dart';
import '../domain/models/puzzle_toast_event.dart';
import '../logic/puzzle_engine.dart';
import '../logic/xp_system.dart';
import '../../../utils/logger_service.dart';
import 'user_provider.dart';

// ── Toast provider ────────────────────────────────────────────────────────────

/// Holds the current pending toast event (null when no toast is active).
/// PuzzleScreen listens to this and triggers the slide-in toast widget.
final puzzleToastProvider = StateProvider<PuzzleToastEvent?>((ref) => null);

// ── Puzzle Notifier ───────────────────────────────────────────────────────────

class PuzzleNotifier extends StateNotifier<AsyncValue<PuzzleState>> {
  PuzzleNotifier(this._engine, this._ref) : super(const AsyncValue.loading()) {
    _init();
  }

  final PuzzleEngine _engine;
  final Ref _ref;

  /// Accumulated total XP for the session (used to detect level-ups).
  int _totalXp = 0;

  /// Accumulated correct answers (used for achievement unlock checks).
  int _totalCorrect = 0;

  void _init() {
    if (_engine.isLimitReached) {
      Log.w('Puzzle: Limit reached (Guest: ${_engine.isGuestLimitReached})');
      state = AsyncValue.error(
        _engine.isGuestLimitReached ? 'guest_limit' : 'free_limit',
        StackTrace.current,
      );
      return;
    }
    final puzzle = _engine.generate();
    Log.i('Puzzle: Initialized with puzzle ${puzzle.handLabel}');
    state = AsyncValue.data(puzzle);
  }

  void nextPuzzle() {
    if (_engine.isLimitReached) {
      Log.w('Puzzle: Limit reached on nextPuzzle');
      state = AsyncValue.error(
        _engine.isGuestLimitReached ? 'guest_limit' : 'free_limit',
        StackTrace.current,
      );
      return;
    }
    final prev = state.valueOrNull;
    final next = _engine.generate(previous: prev);
    Log.i('Puzzle: Generated next puzzle ${next.handLabel}');
    state = AsyncValue.data(next);
  }

  Future<void> submitAnswer(ActionType chosen) async {
    final current = state.valueOrNull;
    if (current == null || current.isAnswered) return;

    Log.i('Puzzle: Submitting answer "$chosen" for puzzle ${current.handLabel}');
    final oldLevel = XpSystem.levelFor(_totalXp);
    final updated = _engine.submitAnswer(current, chosen);
    state = AsyncValue.data(updated);

    Log.d('Puzzle: Result - Correct: ${updated.wasCorrect}, XP Earned: ${updated.xpEarned}');

    // Persist result
    await BjtLocalStorage.recordResult(correct: updated.wasCorrect);
    await BjtLocalStorage.incrementDailyUsed();
    if (_engine.isGuest) {
      await BjtLocalStorage.incrementGuestUsed();
    }

    // Update running totals for toast logic.
    if (updated.wasCorrect) {
      _totalXp += updated.xpEarned;
      _totalCorrect++;
    }

    // Only show toasts for authenticated users.
    final tier = _ref.read(userTierProvider);
    if (tier == UserTier.guest) return;

    // ── Level-up toast ──────────────────────────────────────────────────────
    final newLevel = XpSystem.levelFor(_totalXp);
    if (newLevel > oldLevel) {
      Log.i('Puzzle: Level Up! New Level: $newLevel');
      _ref.read(puzzleToastProvider.notifier).state = PuzzleToastEvent.levelUp(
        level: newLevel,
        title: XpSystem.titleFor(newLevel),
      );
      return; // One toast at a time — level-up takes priority
    }

    // ── Achievement-unlock toast ────────────────────────────────────────────
    _checkAchievementToast(sessionStreak: updated.sessionStreak);
  }

  void _checkAchievementToast({required int sessionStreak}) {
    // Total-correct milestones → achievement IDs
    const correctMilestones = <int, String>{
      1: 'first_win',
      100: 'century',
    };
    // Session-streak milestones → achievement IDs
    const streakMilestones = <int, String>{
      10: 'perfect_ten',
    };

    for (final entry in correctMilestones.entries) {
      if (_totalCorrect == entry.key) {
        _emitAchievementToastById(entry.value);
        return;
      }
    }

    for (final entry in streakMilestones.entries) {
      if (sessionStreak == entry.key) {
        _emitAchievementToastById(entry.value);
        return;
      }
    }
  }

  void _emitAchievementToastById(String id) {
    try {
      final ach = AchievementData.all.firstWhere((a) => a.id == id);
      Log.i('Puzzle: Achievement Unlocked! [${ach.label}]');
      _ref.read(puzzleToastProvider.notifier).state =
          PuzzleToastEvent.achievement(
        emoji: ach.emoji,
        label: ach.label,
      );
    } catch (_) {
      Log.w('Puzzle: Achievement ID "$id" not found in data');
    }
  }
}

// ── Provider ──────────────────────────────────────────────────────────────────

/// Returns a [PuzzleNotifier] initialised with real daily + guest usage from
/// local storage.  Uses [FutureProvider] under the hood via a two-level
/// approach: an async loader that reads storage, then hands off to the
/// synchronous notifier.
final _puzzleInitProvider = FutureProvider.autoDispose<PuzzleEngine>((ref) async {
  final tier = ref.watch(userTierProvider);
  final isGuest = tier == UserTier.guest;
  final isPro = tier == UserTier.pro;

  final dailyUsed = await BjtLocalStorage.getDailyUsed();
  final guestUsed = await BjtLocalStorage.getGuestUsed();

  return PuzzleEngine(
    isPro: isPro,
    isGuest: isGuest,
    dailyUsed: dailyUsed,
    guestUsed: guestUsed,
  );
});

final puzzleProvider =
    StateNotifierProvider.autoDispose<PuzzleNotifier, AsyncValue<PuzzleState>>(
  (ref) {
    final tier = ref.watch(userTierProvider);
    final isGuest = tier == UserTier.guest;
    final isPro = tier == UserTier.pro;

    // Read usage counts synchronously via a cached FutureProvider value.
    // On first load they default to 0; the notifier re-checks after _init.
    // We do a best-effort synchronous read; the async values are fetched
    // below and the notifier is rebuilt when they arrive via `keepAlive`.
    final engineAsync = ref.watch(_puzzleInitProvider);

    final engine = engineAsync.valueOrNull ??
        PuzzleEngine(isPro: isPro, isGuest: isGuest);

    return PuzzleNotifier(engine, ref);
  },
);
