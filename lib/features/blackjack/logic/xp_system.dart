/// XP level system for the Blackjack Teacher app.
class XpSystem {
  XpSystem._();

  /// XP thresholds for each level (index = level number, starting at 1).
  static const List<int> _thresholds = [
    0,
    500,
    1000,
    2000,
    3500,
    5000,
    7500,
    10000,
    15000,
    20000,
    27000,
    35000,
    45000,
    60000,
  ];

  static const List<String> _titles = [
    'Beginner',
    'Novice',
    'Apprentice',
    'Dealer',
    'Cardsharp',
    'Sharpshooter',
    'Strategist',
    'Expert',
    'Grandmaster',
    'Legend',
    'Legend II',
    'Legend III',
    'Legend IV',
    'Legend V',
  ];

  /// Returns the level (1-based) for a given total XP.
  static int levelFor(int xp) {
    int level = 1;
    for (int i = 1; i < _thresholds.length; i++) {
      if (xp >= _thresholds[i]) {
        level = i + 1;
      } else {
        break;
      }
    }
    return level;
  }

  /// Returns the title string for the given level.
  static String titleFor(int level) {
    final idx = (level - 1).clamp(0, _titles.length - 1);
    return _titles[idx];
  }

  /// XP required to reach the next level from current XP.
  static int xpForNextLevel(int xp) {
    final level = levelFor(xp);
    if (level >= _thresholds.length) return _thresholds.last;
    return _thresholds[level];
  }

  /// Base XP for answering correctly.
  static const int correctXp = 100;

  /// Bonus XP for answering within 5 seconds.
  static const int speedBonusXp = 50;
}
