import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '/constants/constants.dart';
import '/environment/env.dart';
import '/main.dart';
import '/utils/logger_service.dart';

part 'authentication_repository.g.dart';

@riverpod
AuthenticationRepository authenticationRepository(
    AuthenticationRepositoryRef ref) {
  return AuthenticationRepository();
}

class AuthenticationRepository {
  const AuthenticationRepository();

  // ── Email / Password ───────────────────────────────────────────────────────

  Future<AuthResponse> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    Log.i('Auth: Attempting Sign In with Email ($email)');
    try {
      final response = await supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      Log.i('Auth: Sign In successful for $email');
      return response;
    } catch (e, stack) {
      Log.e('Auth: Sign In failed for $email', e, stack);
      rethrow;
    }
  }

  Future<AuthResponse> signUpWithEmailPassword({
    required String email,
    required String password,
  }) async {
    Log.i('Auth: Attempting Sign Up with Email ($email)');
    try {
      final response = await supabase.auth.signUp(
        email: email,
        password: password,
      );
      Log.i('Auth: Sign Up successful for $email');
      return response;
    } catch (e, stack) {
      Log.e('Auth: Sign Up failed for $email', e, stack);
      rethrow;
    }
  }

  // ── Magic Link (OTP) ──────────────────────────────────────────────────────

  Future<void> signInWithMagicLink(String email) async {
    Log.i('Auth: Requesting Magic Link for $email');
    try {
      await supabase.auth.signInWithOtp(
        email: email,
        emailRedirectTo: Constants.supabaseLoginCallback,
      );
      Log.i('Auth: Magic Link sent to $email');
    } catch (e, stack) {
      Log.e('Auth: Magic Link request failed for $email', e, stack);
      rethrow;
    }
  }

  Future<AuthResponse> verifyOtp({
    required String email,
    required String token,
    required bool isRegister,
  }) async {
    Log.i('Auth: Verifying OTP for $email (isRegister: $isRegister)');
    try {
      final response = await supabase.auth.verifyOTP(
        email: email,
        token: token,
        type: isRegister ? OtpType.signup : OtpType.magiclink,
      );
      Log.i('Auth: OTP verification successful for $email');
      return response;
    } catch (e, stack) {
      Log.e('Auth: OTP verification failed for $email', e, stack);
      rethrow;
    }
  }

  // ── Google ─────────────────────────────────────────────────────────────────

  Future<AuthResponse> signInWithGoogle() async {
    Log.i('Auth: Starting Google Sign In');
    try {
      final googleSignIn = GoogleSignIn(
        clientId: Env.googleClientId,
        serverClientId: Env.googleServerClientId,
        scopes: [
          Constants.googleEmailScope,
          Constants.googleUserInfoScope,
        ],
      );

      final googleUser = await googleSignIn.signIn();
      if (googleUser == null) {
        Log.w('Auth: Google Sign In cancelled by user');
        throw Exception('Google sign-in was cancelled.');
      }

      final googleAuth = await googleUser.authentication;
      final accessToken = googleAuth.accessToken;
      final idToken = googleAuth.idToken;

      if (idToken == null) {
        Log.e('Auth: Google Sign In failed - no ID token');
        throw Exception('Google sign-in failed: no ID token returned.');
      }

      final response = await supabase.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        accessToken: accessToken,
      );
      Log.i('Auth: Google Sign In successful');
      return response;
    } catch (e, stack) {
      Log.e('Auth: Google Sign In error', e, stack);
      rethrow;
    }
  }

  // ── Apple ──────────────────────────────────────────────────────────────────

  Future<AuthResponse> signInWithApple() async {
    Log.i('Auth: Starting Apple Sign In');
    try {
      final rawNonce = supabase.auth.generateRawNonce();
      final hashedNonce = sha256.convert(utf8.encode(rawNonce)).toString();

      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: hashedNonce,
      );

      final idToken = credential.identityToken;
      if (idToken == null) {
        Log.e('Auth: Apple Sign In failed - no identity token');
        throw Exception('Apple sign-in failed: no identity token returned.');
      }

      final response = await supabase.auth.signInWithIdToken(
        provider: OAuthProvider.apple,
        idToken: idToken,
        nonce: rawNonce,
      );
      Log.i('Auth: Apple Sign In successful');
      return response;
    } catch (e, stack) {
      Log.e('Auth: Apple Sign In error', e, stack);
      rethrow;
    }
  }

  // ── Sign Out ───────────────────────────────────────────────────────────────

  Future<void> signOut() async {
    Log.i('Auth: Starting Sign Out');
    try {
      final googleSignIn = GoogleSignIn();
      if (await googleSignIn.isSignedIn()) {
        await googleSignIn.signOut();
        Log.d('Auth: Google Sign Out successful');
      }
    } catch (e, stack) {
      Log.w('Auth: Google signout error (ignoring)', e, stack);
    }
    try {
      await supabase.auth.signOut();
      Log.i('Auth: Supabase Sign Out successful');
    } catch (e, stack) {
      Log.e('Auth: Supabase Sign Out failed', e, stack);
      rethrow;
    }
  }

  // ── Guest mode (local-only concept) ───────────────────────────────────────

  Future<bool> isGuestMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(Constants.isGuestModeKey) ?? false;
  }

  Future<void> setIsGuestMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(Constants.isGuestModeKey, value);
  }

  // ── Legacy helpers (used by profile/onboarding flows) ─────────────────────

  Future<bool> isExistAccount() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(Constants.isExistAccountKey) ?? false;
  }

  Future<void> setIsExistAccount(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(Constants.isExistAccountKey, value);
  }
}
