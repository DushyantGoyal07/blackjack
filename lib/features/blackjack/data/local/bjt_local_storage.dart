import 'package:shared_preferences/shared_preferences.dart';
import '../../../../utils/logger_service.dart';

/// Persists session and achievement data using SharedPreferences.
class BjtLocalStorage {
  BjtLocalStorage._();

  static const _keyDailyDate = 'bjt_daily_date';
  static const _keyDailyUsed = 'bjt_daily_used';
  static const _keyStreak = 'bjt_streak';
  static const _keyLastStreakDate = 'bjt_last_streak_date';
  static const _keyTotalPuzzles = 'bjt_total_puzzles';
  static const _keyTotalCorrect = 'bjt_total_correct';
  static const _keyAchievementPrefix = 'bjt_ach_';
  static const _keyGuestUsed = 'bjt_guest_used';

  // ── Daily session ─────────────────────────────────────────────────────────

  /// Returns how many puzzles the user has played today.
  static Future<int> getDailyUsed() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(_keyDailyDate) ?? '';
    final today = _todayKey();
    if (stored != today) {
      Log.d('Storage: New day detected ($today), resetting daily counters');
      // New day — reset counter
      await prefs.setString(_keyDailyDate, today);
      await prefs.setInt(_keyDailyUsed, 0);
      return 0;
    }
    return prefs.getInt(_keyDailyUsed) ?? 0;
  }

  static Future<void> incrementDailyUsed() async {
    final prefs = await SharedPreferences.getInstance();
    final current = await getDailyUsed();
    final next = current + 1;
    Log.d('Storage: Incrementing daily used to $next');
    await prefs.setInt(_keyDailyUsed, next);
  }

  // ── Streak ────────────────────────────────────────────────────────────────

  static Future<int> getStreak() async {
    final prefs = await SharedPreferences.getInstance();
    final lastDate = prefs.getString(_keyLastStreakDate) ?? '';
    final today = _todayKey();
    final yesterday = _yesterdayKey();

    if (lastDate == today) {
      return prefs.getInt(_keyStreak) ?? 0;
    } else if (lastDate == yesterday) {
      // Streak still valid (played yesterday)
      return prefs.getInt(_keyStreak) ?? 0;
    } else {
      // Streak broken — reset
      await prefs.setInt(_keyStreak, 0);
      return 0;
    }
  }

  static Future<void> markStreakToday() async {
    final prefs = await SharedPreferences.getInstance();
    final lastDate = prefs.getString(_keyLastStreakDate) ?? '';
    final today = _todayKey();
    final yesterday = _yesterdayKey();

    if (lastDate == today) return; // Already counted today

    int streak = prefs.getInt(_keyStreak) ?? 0;
    if (lastDate == yesterday) {
      streak += 1;
      Log.i('Storage: Streak continued! New streak: $streak');
    } else {
      streak = 1; // Reset
      Log.i('Storage: New streak started: $streak');
    }
    await prefs.setInt(_keyStreak, streak);
    await prefs.setString(_keyLastStreakDate, today);
  }

  // ── All-time stats ────────────────────────────────────────────────────────

  static Future<int> getTotalPuzzles() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyTotalPuzzles) ?? 0;
  }

  static Future<int> getTotalCorrect() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyTotalCorrect) ?? 0;
  }

  static Future<void> recordResult({required bool correct}) async {
    final prefs = await SharedPreferences.getInstance();
    final total = (prefs.getInt(_keyTotalPuzzles) ?? 0) + 1;
    final totalCorrect =
        (prefs.getInt(_keyTotalCorrect) ?? 0) + (correct ? 1 : 0);
    
    Log.d('Storage: Recording result - Total: $total, Total Correct: $totalCorrect');
    await prefs.setInt(_keyTotalPuzzles, total);
    await prefs.setInt(_keyTotalCorrect, totalCorrect);
    if (correct) await markStreakToday();
  }

  // ── Guest round counter ───────────────────────────────────────────────────

  /// Returns how many puzzles a guest has played today.
  static Future<int> getGuestUsed() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(_keyDailyDate) ?? '';
    final today = _todayKey();
    if (stored != today) return 0; // New day, counter not set yet
    return prefs.getInt(_keyGuestUsed) ?? 0;
  }

  static Future<void> incrementGuestUsed() async {
    final prefs = await SharedPreferences.getInstance();
    final current = await getGuestUsed();
    final next = current + 1;
    Log.d('Storage: Incrementing guest used to $next');
    await prefs.setInt(_keyGuestUsed, next);
  }

  // ── Achievements ──────────────────────────────────────────────────────────

  static Future<int> getAchievementProgress(String id) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('$_keyAchievementPrefix$id') ?? 0;
  }

  static Future<void> setAchievementProgress(String id, int progress) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('$_keyAchievementPrefix$id', progress);
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  static String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month}-${now.day}';
  }

  static String _yesterdayKey() {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return '${yesterday.year}-${yesterday.month}-${yesterday.day}';
  }
}
