import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock/mock_data.dart';
import '../domain/enums/action_type.dart';
import '../domain/models/leaderboard_entry.dart';

// ── Leaderboard period provider ───────────────────────────────────────────────

final leaderboardPeriodProvider =
    StateProvider<LeaderboardPeriod>((ref) => LeaderboardPeriod.weekly);

// ── Leaderboard data provider ─────────────────────────────────────────────────

/// Returns mock leaderboard entries for the given [period].
/// In production, replace with a Supabase query per period.
final leaderboardProvider = FutureProvider.family<List<LeaderboardEntry>,
    LeaderboardPeriod>((ref, period) async {
  // Simulate network delay
  await Future.delayed(const Duration(milliseconds: 400));
  // All periods return the same mock data for now
  return MockData.mockLeaderboard;
});
