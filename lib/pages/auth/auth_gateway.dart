import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../components/layout/main_navigation_shell.dart';
import '../../state/auth_provider.dart';
import 'login_screen.dart';
import 'starter_challenge_screen.dart';

/// Routes between LoginScreen and MainNavigationShell depending on authentication state
class AuthGateway extends StatelessWidget {
  const AuthGateway({super.key, this.home = const MainNavigationShell()});
  final Widget home;

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    if (authProvider.isAuthenticated) {
      if (authProvider.currentUser!.learning.needsStarterChallenge) {
        return StarterChallengeScreen(
          key: ValueKey(authProvider.currentUser!.id),
        );
      }
      return home;
    }

    return const LoginScreen();
  }
}
