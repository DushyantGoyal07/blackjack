import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../constants/constants.dart';
import '../../../../app_boilerplate/profile/ui/view_model/profile_view_model.dart';
import '../../repository/authentication_repository.dart';
import '../../ui/state/authentication_state.dart';
import '../../../../features/blackjack/providers/user_provider.dart';

part 'authentication_view_model.g.dart';

@riverpod
class AuthenticationViewModel extends _$AuthenticationViewModel {
  late AuthenticationRepository _repository;

  @override
  FutureOr<AuthenticationState> build() async {
    _repository = ref.read(authenticationRepositoryProvider);
    // State is now derived from supabaseAuthProvider stream — we just return
    // an empty state here; the WelcomeScreen listens to the Supabase stream
    // directly for navigation.
    return const AuthenticationState();
  }

  // ── Email / Password ───────────────────────────────────────────────────────

  Future<void> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    state = const AsyncValue.loading();
    final result = await AsyncValue.guard(
      () => _repository.signInWithEmailPassword(
        email: email,
        password: password,
      ),
    );
    await _handleAuthResult(result);
  }

  Future<void> signUpWithEmailPassword({
    required String email,
    required String password,
  }) async {
    state = const AsyncValue.loading();
    final result = await AsyncValue.guard(
      () => _repository.signUpWithEmailPassword(
        email: email,
        password: password,
      ),
    );
    await _handleAuthResult(result, isRegister: true);
  }

  // ── Magic Link (OTP) ──────────────────────────────────────────────────────

  Future<void> signInWithMagicLink(String email) async {
    state = const AsyncValue.loading();
    final result =
        await AsyncValue.guard(() => _repository.signInWithMagicLink(email));
    if (result is AsyncError) {
      state = AsyncError(result.error.toString(), StackTrace.current);
      return;
    }
    state = const AsyncData(AuthenticationState());
  }

  Future<void> verifyOtp({
    required String email,
    required String token,
    required bool isRegister,
  }) async {
    state = const AsyncValue.loading();
    final result = await AsyncValue.guard(
      () => _repository.verifyOtp(
        email: email,
        token: token,
        isRegister: isRegister,
      ),
    );
    await _handleAuthResult(result, isRegister: isRegister);
  }

  // ── Social ─────────────────────────────────────────────────────────────────

  Future<void> signInWithGoogle() async {
    state = const AsyncValue.loading();
    final result = await AsyncValue.guard(_repository.signInWithGoogle);
    await _handleAuthResult(result);
  }

  Future<void> signInWithApple() async {
    state = const AsyncValue.loading();
    final result = await AsyncValue.guard(_repository.signInWithApple);
    await _handleAuthResult(result);
  }

  // ── Sign Out ───────────────────────────────────────────────────────────────

  Future<void> signOut() async {
    state = const AsyncValue.loading();
    final result = await AsyncValue.guard(_repository.signOut);
    if (result is AsyncError) {
      state = AsyncError(result.error.toString(), StackTrace.current);
      return;
    }
    // Clear guest mode flag
    ref.read(isGuestModeProvider.notifier).state = false;
    await _repository.setIsGuestMode(false);
    state = const AsyncData(AuthenticationState());
  }

  // ── Guest mode ─────────────────────────────────────────────────────────────

  Future<void> setIsGuestMode() async {
    ref.read(isGuestModeProvider.notifier).state = true;
    await _repository.setIsGuestMode(true);
  }

  // ── Profile update (called after OAuth sign-in) ───────────────────────────

  Future<void> updateProfile(User user) async {
    String? name;
    String? avatar;
    final metaData = user.userMetadata;
    if (metaData != null) {
      name = metaData['full_name'] as String?;
      avatar = metaData['avatar_url'] as String?;
    }
    ref.read(profileViewModelProvider.notifier).updateProfile(
          email: user.email,
          name: name,
          avatar: avatar,
        );
  }

  // ── Legacy helpers ─────────────────────────────────────────────────────────

  Future<bool> isGuestMode() async => _repository.isGuestMode();

  // ── Private ────────────────────────────────────────────────────────────────

  Future<void> _handleAuthResult(
    AsyncValue result, {
    bool isRegister = false,
  }) async {
    if (result is AsyncError) {
      state = AsyncError(result.error.toString(), StackTrace.current);
      return;
    }

    final AuthResponse? authResponse = result.value;
    debugPrint(
        '${Constants.tag} [AuthViewModel._handleAuthResult] user: ${authResponse?.user?.toJson()}');

    if (authResponse == null) {
      state = AsyncError('Unexpected error occurred.', StackTrace.current);
      return;
    }

    // Track "has existing account" for onboarding logic.
    final isExistAccount = await _repository.isExistAccount();
    if (!isExistAccount) {
      await _repository.setIsExistAccount(true);
    }

    if (authResponse.user != null) {
      await updateProfile(authResponse.user!);
    }

    // Clear guest mode when signing in.
    ref.read(isGuestModeProvider.notifier).state = false;
    await _repository.setIsGuestMode(false);

    state = AsyncData(
      AuthenticationState(
        authResponse: authResponse,
        isRegisterSuccessfully: isRegister && !isExistAccount,
        isSignInSuccessfully: true,
      ),
    );
  }
}
