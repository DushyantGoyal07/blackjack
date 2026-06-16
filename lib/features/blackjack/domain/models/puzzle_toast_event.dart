/// The type of event that triggers a puzzle-page toast notification.
enum PuzzleToastType { levelUp, achievementUnlocked }

/// Carries all data needed to render a toast on the puzzle page.
class PuzzleToastEvent {
  const PuzzleToastEvent({
    required this.type,
    this.level,
    this.levelTitle,
    this.achievementEmoji,
    this.achievementLabel,
  });

  final PuzzleToastType type;

  // ── Level-up fields ────────────────────────────────────────────────────────
  final int? level;
  final String? levelTitle;

  // ── Achievement fields ─────────────────────────────────────────────────────
  final String? achievementEmoji;
  final String? achievementLabel;

  factory PuzzleToastEvent.levelUp({required int level, required String title}) {
    return PuzzleToastEvent(
      type: PuzzleToastType.levelUp,
      level: level,
      levelTitle: title,
    );
  }

  factory PuzzleToastEvent.achievement({
    required String emoji,
    required String label,
  }) {
    return PuzzleToastEvent(
      type: PuzzleToastType.achievementUnlocked,
      achievementEmoji: emoji,
      achievementLabel: label,
    );
  }
}
