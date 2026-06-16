/// An achievement that a user can earn.
class Achievement {
  const Achievement({
    required this.id,
    required this.emoji,
    required this.label,
    required this.description,
    required this.isPro,
    required this.targetProgress,
    this.currentProgress = 0,
    this.isUnlocked = false,
  });

  final String id;
  final String emoji;
  final String label;
  final String description;

  /// Whether this achievement requires a Pro subscription.
  final bool isPro;

  /// Total required for unlock (e.g. 100 correct answers).
  final int targetProgress;
  final int currentProgress;
  final bool isUnlocked;

  bool get hasProgress => !isUnlocked && currentProgress > 0;

  double get progressFraction =>
      targetProgress == 0 ? 0 : (currentProgress / targetProgress).clamp(0.0, 1.0);

  Achievement copyWith({
    int? currentProgress,
    bool? isUnlocked,
  }) {
    return Achievement(
      id: id,
      emoji: emoji,
      label: label,
      description: description,
      isPro: isPro,
      targetProgress: targetProgress,
      currentProgress: currentProgress ?? this.currentProgress,
      isUnlocked: isUnlocked ?? this.isUnlocked,
    );
  }
}

/// The full list of achievements (hard-coded data).
class AchievementData {
  AchievementData._();

  static const List<Achievement> all = [
    Achievement(
      id: 'first_win',
      emoji: '🏆',
      label: 'First Win',
      description: 'Win your first puzzle.',
      isPro: false,
      targetProgress: 1,
      isUnlocked: true,
    ),
    Achievement(
      id: 'hot_streak',
      emoji: '🔥',
      label: 'Hot Streak',
      description: 'Maintain a 7-day streak.',
      isPro: false,
      targetProgress: 7,
    ),
    Achievement(
      id: 'century',
      emoji: '💯',
      label: 'Century',
      description: 'Get 100 correct answers.',
      isPro: false,
      targetProgress: 100,
      currentProgress: 68,
    ),
    Achievement(
      id: 'perfect_ten',
      emoji: '🎯',
      label: 'Perfect Ten',
      description: '10 correct in a row.',
      isPro: false,
      targetProgress: 10,
      currentProgress: 6,
    ),
    // ── Pro achievements ────────────────────────────────────────────────────
    Achievement(
      id: 'speed_demon',
      emoji: '⚡',
      label: 'Speed Demon',
      description: 'Answer 10 in under 30s each.',
      isPro: true,
      targetProgress: 10,
    ),
    Achievement(
      id: 'grandmaster',
      emoji: '👑',
      label: 'Grandmaster',
      description: '95% accuracy over 500 puzzles.',
      isPro: true,
      targetProgress: 500,
    ),
    Achievement(
      id: 'iron_nerve',
      emoji: '🧠',
      label: 'Iron Nerve',
      description: 'Complete a ranked run without errors.',
      isPro: true,
      targetProgress: 1,
    ),
    Achievement(
      id: 'the_vault',
      emoji: '🔐',
      label: 'The Vault',
      description: 'Complete all strategy table cells.',
      isPro: true,
      targetProgress: 280,
    ),
  ];
}
