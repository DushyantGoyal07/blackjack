import 'package:flutter/material.dart';

import '../../domain/enums/action_type.dart';
import '../../domain/models/bjt_user.dart';
import '../../domain/models/leaderboard_entry.dart';

/// All static mock data used when there is no backend.
class MockData {
  MockData._();

  // ── Mock User (Free tier) ─────────────────────────────────────────────────
  static final BjtUser mockUser = BjtUser(
    name: 'Marcus Rivera',
    username: 'softseventeen',
    initials: 'MR',
    tier: UserTier.free,
    level: 14,
    levelTitle: 'Sharpshooter',
    xp: 2840,
    xpForNextLevel: 4000,
    totalPuzzles: 1284,
    accuracy: 0.87,
    bestStreak: 42,
    currentStreak: 4,
    weeklyRank: 7,
    rankChange: 3,
    avatarColor: const Color(0xFF9B59F5),
  );

  // ── Mock Leaderboard ──────────────────────────────────────────────────────
  static final List<LeaderboardEntry> mockLeaderboard = [
    const LeaderboardEntry(
      rank: 1,
      username: 'softseventeen',
      initials: 'SO',
      score: 94210,
      avatarColor: Colors.amber,
    ),
    const LeaderboardEntry(
      rank: 2,
      username: 'acehound',
      initials: 'AC',
      score: 91420,
      avatarColor: Colors.grey,
    ),
    const LeaderboardEntry(
      rank: 3,
      username: 'edgewise',
      initials: 'ED',
      score: 88300,
      avatarColor: Colors.orange,
    ),
    const LeaderboardEntry(
      rank: 4,
      username: 'doubledeep',
      initials: 'DO',
      score: 85700,
      flag: '🇯🇵',
    ),
    const LeaderboardEntry(
      rank: 5,
      username: 'splitqueen',
      initials: 'SP',
      score: 82140,
      flag: '🇪🇸',
    ),
    const LeaderboardEntry(
      rank: 6,
      username: 'hardtotals',
      initials: 'HA',
      score: 79880,
      flag: '🇨🇦',
    ),
    LeaderboardEntry(
      rank: 7,
      username: 'marcus (you)',
      initials: 'MA',
      score: 76420,
      flag: '🇺🇸',
      isCurrentUser: true,
      avatarColor: const Color(0xFF9B59F5),
    ),
    const LeaderboardEntry(
      rank: 8,
      username: 'basicbasic',
      initials: 'BA',
      score: 73190,
      flag: '🇦🇺',
    ),
  ];

  // ── Today's session defaults ──────────────────────────────────────────────
  static const int todayPuzzles = 0;
  static const int dailyLimit = 30;
  static const double todayAccuracy = 0.0;
}
