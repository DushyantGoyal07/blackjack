class Routes {
  Routes._();

  static const splash = '/';
  static const welcome = '/welcome';
  static const register = '/register';
  static const login = '/login';
  static const otp = '/otp';
  static const onboarding = '/onboarding';
  static const main = '/main';
  static const accountInformation = '/accountInformation';
  static const appearances = '/appearances';
  static const languages = '/languages';
  static const premium = '/premium';
}

/// Routes used exclusively by the Blackjack Teacher feature set.
class BjtRoutes {
  BjtRoutes._();

  // ── Shell tabs (StatefulShellRoute branches) ───────────────────────────
  static const home = '/home';
  static const strategy = '/strategy';
  static const ranks = '/ranks';
  static const profile = '/profile';

  // ── Full-screen pages (pushed on top, no bottom nav) ────────────────────
  static const puzzle = '/puzzle';
  static const upgrade = '/upgrade';

  // ── Auth redirect target after splash ───────────────────────────────────
  static const welcome = '/welcome';
}
