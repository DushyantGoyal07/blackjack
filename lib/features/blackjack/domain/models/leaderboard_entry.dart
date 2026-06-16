import 'package:flutter/material.dart';

/// A single entry in the leaderboard.
class LeaderboardEntry {
  const LeaderboardEntry({
    required this.rank,
    required this.username,
    required this.initials,
    required this.score,
    this.flag,
    this.avatarColor,
    this.isCurrentUser = false,
  });

  final int rank;
  final String username;
  final String initials;
  final int score;

  /// Optional country flag emoji.
  final String? flag;
  final Color? avatarColor;
  final bool isCurrentUser;

  String get formattedScore {
    if (score >= 1000) {
      return '${(score / 1000).toStringAsFixed(1)}k pts';
    }
    return '$score pts';
  }
}
