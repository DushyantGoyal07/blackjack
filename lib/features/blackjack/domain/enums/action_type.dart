/// The four possible player actions in blackjack.
enum ActionType {
  hit,
  stand,
  double,
  split;

  String get label {
    switch (this) {
      case ActionType.hit:
        return 'Hit';
      case ActionType.stand:
        return 'Stand';
      case ActionType.double:
        return 'Double';
      case ActionType.split:
        return 'Split';
    }
  }

  String get shortcut {
    switch (this) {
      case ActionType.hit:
        return 'H';
      case ActionType.stand:
        return 'S';
      case ActionType.double:
        return 'D';
      case ActionType.split:
        return 'P';
    }
  }
}

/// Whether the player hand is hard, soft, or a pair.
enum HandType { hard, soft, pair }

/// Which user tier the current session belongs to.
enum UserTier { guest, free, pro }

/// Leaderboard time filter.
enum LeaderboardPeriod {
  daily,
  weekly,
  monthly,
  allTime;

  String get label {
    switch (this) {
      case LeaderboardPeriod.daily:
        return 'Daily';
      case LeaderboardPeriod.weekly:
        return 'Weekly';
      case LeaderboardPeriod.monthly:
        return 'Monthly';
      case LeaderboardPeriod.allTime:
        return 'All-time';
    }
  }
}

/// Which tab is active in the strategy chart.
enum StrategyTableType {
  hard,
  soft,
  pairs;

  String get label {
    switch (this) {
      case StrategyTableType.hard:
        return 'Hard totals';
      case StrategyTableType.soft:
        return 'Soft totals';
      case StrategyTableType.pairs:
        return 'Pairs totals';
    }
  }
}
