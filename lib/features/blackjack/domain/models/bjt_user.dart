import 'package:flutter/material.dart';

import '../enums/action_type.dart';

/// Immutable data class representing the current user in the blackjack app.
class BjtUser {
  const BjtUser({
    required this.name,
    required this.username,
    required this.initials,
    required this.tier,
    required this.level,
    required this.levelTitle,
    required this.xp,
    required this.xpForNextLevel,
    required this.totalPuzzles,
    required this.accuracy,
    required this.bestStreak,
    required this.currentStreak,
    required this.weeklyRank,
    required this.rankChange,
    this.avatarColor,
  });

  final String name;
  final String username;

  /// Two-letter initials for the avatar.
  final String initials;
  final UserTier tier;
  final int level;
  final String levelTitle;
  final int xp;
  final int xpForNextLevel;
  final int totalPuzzles;

  /// 0.0–1.0
  final double accuracy;
  final int bestStreak;
  final int currentStreak;
  final int weeklyRank;

  /// Positive = moved up, negative = moved down
  final int rankChange;
  final Color? avatarColor;

  int get accuracyPct => (accuracy * 100).round();

  BjtUser copyWith({
    String? name,
    String? username,
    String? initials,
    UserTier? tier,
    int? level,
    String? levelTitle,
    int? xp,
    int? xpForNextLevel,
    int? totalPuzzles,
    double? accuracy,
    int? bestStreak,
    int? currentStreak,
    int? weeklyRank,
    int? rankChange,
    Color? avatarColor,
  }) {
    return BjtUser(
      name: name ?? this.name,
      username: username ?? this.username,
      initials: initials ?? this.initials,
      tier: tier ?? this.tier,
      level: level ?? this.level,
      levelTitle: levelTitle ?? this.levelTitle,
      xp: xp ?? this.xp,
      xpForNextLevel: xpForNextLevel ?? this.xpForNextLevel,
      totalPuzzles: totalPuzzles ?? this.totalPuzzles,
      accuracy: accuracy ?? this.accuracy,
      bestStreak: bestStreak ?? this.bestStreak,
      currentStreak: currentStreak ?? this.currentStreak,
      weeklyRank: weeklyRank ?? this.weeklyRank,
      rankChange: rankChange ?? this.rankChange,
      avatarColor: avatarColor ?? this.avatarColor,
    );
  }
}
