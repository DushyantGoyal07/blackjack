import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../constants/constants.dart';
import '../../../routing/routes.dart';
import '../../../main.dart';
import '../../../app_boilerplate/authentication/ui/view_model/authentication_view_model.dart';
import '../../common/ui/widgets/loading.dart';
import '../../blackjack/providers/user_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkLoginStatus();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Loading(),
      ),
    );
  }

  Future<void> _checkLoginStatus() async {
    final isLoggedIn = supabase.auth.currentSession != null;
    final isGuestMode =
        await ref.read(authenticationViewModelProvider.notifier).isGuestMode();
    debugPrint(
        '${Constants.tag} [SplashScreen._checkLoginStatus] isLoggedIn = $isLoggedIn, isGuestMode = $isGuestMode');
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    if (isLoggedIn || isGuestMode) {
      if (isGuestMode) {
        ref.read(isGuestModeProvider.notifier).state = true;
      }
      context.pushReplacement(BjtRoutes.home);
    } else {
      context.pushReplacement(Routes.welcome);
    }
  }
}
