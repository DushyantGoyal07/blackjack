import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../extensions/build_context_extension.dart';
import '../../../app_boilerplate/authentication/ui/widgets/horizontal_divider.dart';
import '../../../app_boilerplate/authentication/ui/widgets/social_sign_in.dart';
import '../../../features/common/ui/widgets/common_back_button.dart';
import '../../../generated/locale_keys.g.dart';
import '../../../routing/routes.dart';
import '../../../theme/bjt_colors.dart';
import '../../../utils/global_loading.dart';
import '../../../utils/validator.dart';

import '../../profile/ui/view_model/profile_view_model.dart';
import 'view_model/authentication_view_model.dart';

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  bool _isSignUp = false;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (_isSignUp) {
      await ref
          .read(authenticationViewModelProvider.notifier)
          .signUpWithEmailPassword(email: email, password: password);
    } else {
      await ref
          .read(authenticationViewModelProvider.notifier)
          .signInWithEmailPassword(email: email, password: password);
    }
  }

  void _goToNextScreen() async {
    Global.hideLoading();
    final wasShowOnboarding =
        await ref.read(profileViewModelProvider.notifier).wasShowOnboarding();
    if (!wasShowOnboarding) {
      if (mounted) context.go(Routes.onboarding);
      return;
    }
    if (mounted) context.go(BjtRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authenticationViewModelProvider, (previous, next) {
      if (next is AsyncLoading) {
        Global.showLoading(context);
      } else {
        Global.hideLoading();
      }

      if (next is AsyncError) {
        context.showErrorSnackBar(next.error.toString());
      }

      if (next is AsyncData && next.value?.isSignInSuccessfully == true) {
        _goToNextScreen();
      }
    });

    return Scaffold(
      backgroundColor: BjtColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 48),

                    // ── Title ──────────────────────────────────────────────
                    Text(
                      _isSignUp ? 'Create account' : LocaleKeys.signIn.tr(),
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: BjtColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isSignUp
                          ? 'Track stats, earn achievements, and compete.'
                          : 'Welcome back — let\'s train.',
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        color: BjtColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 32),

                    // ── Email field ────────────────────────────────────────
                    _Label('Email'),
                    const SizedBox(height: 6),
                    _InputField(
                      controller: _emailController,
                      hintText: 'you@email.com',
                      keyboardType: TextInputType.emailAddress,
                      validator: notEmptyEmailValidator,
                    ),
                    const SizedBox(height: 16),

                    // ── Password field ─────────────────────────────────────
                    _Label('Password'),
                    const SizedBox(height: 6),
                    _InputField(
                      controller: _passwordController,
                      hintText: _isSignUp ? 'Min 8 characters' : 'Your password',
                      obscureText: _obscurePassword,
                      suffixIcon: GestureDetector(
                        onTap: () =>
                            setState(() => _obscurePassword = !_obscurePassword),
                        child: Icon(
                          _obscurePassword
                              ? Icons.visibility_off_rounded
                              : Icons.visibility_rounded,
                          color: BjtColors.textMuted,
                          size: 20,
                        ),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Password is required';
                        if (_isSignUp && v.length < 8) {
                          return 'Must be at least 8 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 28),

                    // ── Submit button ──────────────────────────────────────
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: BjtColors.brandGradient,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: TextButton(
                          onPressed: _submit,
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Text(
                            _isSignUp ? 'Create account' : 'Sign in',
                            style: GoogleFonts.spaceGrotesk(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ── Toggle sign-in / sign-up ───────────────────────────
                    Center(
                      child: TextButton(
                        onPressed: () =>
                            setState(() => _isSignUp = !_isSignUp),
                        child: Text(
                          _isSignUp
                              ? 'Already have an account? Sign in'
                              : 'Don\'t have an account? Sign up',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            color: BjtColors.accentPurple,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),

                    // ── Divider + social ───────────────────────────────────
                    const HorizontalDivider(),
                    const SizedBox(height: 16),
                    const SocialSignIn(),
                    const SizedBox(height: 24),

                    // ── Magic link option ──────────────────────────────────
                    Center(
                      child: TextButton(
                        onPressed: () => context.push(Routes.login),
                        child: Text(
                          'Sign in with magic link instead',
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: BjtColors.textMuted,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Back button ────────────────────────────────────────────────
            Positioned(
              top: 16,
              left: 16,
              child: CommonBackButton(),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Helpers ───────────────────────────────────────────────────────────────────

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: BjtColors.textSecondary,
        letterSpacing: 0.3,
      ),
    );
  }
}

class _InputField extends StatelessWidget {
  const _InputField({
    required this.controller,
    required this.hintText,
    this.keyboardType,
    this.obscureText = false,
    this.suffixIcon,
    this.validator,
  });

  final TextEditingController controller;
  final String hintText;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      style: GoogleFonts.inter(
        color: BjtColors.textPrimary,
        fontSize: 15,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: GoogleFonts.inter(
          color: BjtColors.textMuted,
          fontSize: 15,
        ),
        filled: true,
        fillColor: BjtColors.surfaceElevated,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: BjtColors.borderSubtle),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: BjtColors.borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
              const BorderSide(color: BjtColors.accentPurple, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: BjtColors.error),
        ),
        suffixIcon: suffixIcon != null
            ? Padding(
                padding: const EdgeInsets.only(right: 12),
                child: suffixIcon,
              )
            : null,
        suffixIconConstraints: const BoxConstraints(minWidth: 40),
      ),
      validator: validator,
    );
  }
}
