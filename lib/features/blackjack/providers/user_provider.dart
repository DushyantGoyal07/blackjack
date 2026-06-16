import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '/main.dart';
import '../data/local/bjt_local_storage.dart';
import '../domain/models/bjt_user.dart';
import '../domain/enums/action_type.dart';

// ── Supabase Auth Stream ──────────────────────────────────────────────────────

/// Single source of truth for Supabase auth state.
/// Emits [AuthState] every time the session changes (sign-in, sign-out, token
/// refresh, etc.).  All derived providers must watch this instead of reading
/// SharedPreferences `isLoginKey`.
final supabaseAuthProvider = StreamProvider<AuthState>((ref) {
  return supabase.auth.onAuthStateChange;
});

// ── Guest mode flag ───────────────────────────────────────────────────────────

/// True when the user explicitly chose "Continue as guest".
/// Reset to false on every sign-in / sign-out.
final isGuestModeProvider = StateProvider<bool>((ref) {
  // Initialise from SharedPreferences (async, so default to false and let the
  // welcome screen set it once it reads the persisted value).
  return false;
});

// ── User tier ─────────────────────────────────────────────────────────────────

/// Provides the current [UserTier] derived from live auth + guest flag.
final userTierProvider = Provider<UserTier>((ref) {
  final authAsync = ref.watch(supabaseAuthProvider);
  final isGuest = ref.watch(isGuestModeProvider);

  // While the auth stream is loading, treat as guest to avoid flicker.
  final session = authAsync.valueOrNull?.session;

  if (session != null) {
    // Authenticated — in production, check Pro status from your DB / RevenueCat.
    return UserTier.free;
  }

  if (isGuest) return UserTier.guest;

  // Not logged in and hasn't chosen guest → guest (welcome screen shows).
  return UserTier.guest;
});

// ── Current Supabase user ─────────────────────────────────────────────────────

/// The currently signed-in Supabase [User], or null for guest / signed-out.
final currentSupabaseUserProvider = Provider<User?>((ref) {
  final authAsync = ref.watch(supabaseAuthProvider);
  return authAsync.valueOrNull?.session?.user;
});

// ── Current BJT user ──────────────────────────────────────────────────────────

/// Provides the current [BjtUser].
/// When [UserTier.guest], returns null.
/// For logged-in users, builds a [BjtUser] from the Supabase user metadata
/// (falls back to mock stats until a real DB is wired).
final currentBjtUserProvider = Provider<BjtUser?>((ref) {
  final tier = ref.watch(userTierProvider);
  if (tier == UserTier.guest) return null;

  final supaUser = ref.watch(currentSupabaseUserProvider);

  // Extract display name from metadata (set by Google/Apple providers).
  final meta = supaUser?.userMetadata;
  final name = (meta?['full_name'] as String?)?.trim().isNotEmpty == true
      ? meta!['full_name'] as String
      : (supaUser?.email ?? 'Player');
  final initials = _initials(name);

  // Build a BjtUser — XP / level / stats will come from Supabase DB later.
  return BjtUser(
    name: name,
    username: _handle(name),
    initials: initials,
    tier: tier,
    level: 1,
    levelTitle: 'Beginner',
    xp: 0,
    xpForNextLevel: 500,
    totalPuzzles: 0,
    accuracy: 0,
    bestStreak: 0,
    currentStreak: 0,
    weeklyRank: 0,
    rankChange: 0,
  );
});

// ── Daily usage + streak ──────────────────────────────────────────────────────

final dailyUsedProvider = FutureProvider<int>((ref) async {
  return BjtLocalStorage.getDailyUsed();
});

final streakProvider = FutureProvider<int>((ref) async {
  return BjtLocalStorage.getStreak();
});

// ── Helpers ───────────────────────────────────────────────────────────────────

String _initials(String name) {
  final parts = name.trim().split(RegExp(r'\s+'));
  if (parts.length >= 2) {
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
  return name.length >= 2 ? name.substring(0, 2).toUpperCase() : name.toUpperCase();
}

String _handle(String name) {
  return name.toLowerCase().replaceAll(RegExp(r'\s+'), '_');
}
