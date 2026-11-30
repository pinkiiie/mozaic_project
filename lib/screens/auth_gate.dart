import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import 'home_shell.dart';
import 'welcome_screen.dart';

/// Shows the app when someone is logged in, the welcome screen otherwise.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) => store.loggedIn ? const HomeShell() : const WelcomeScreen(),
    );
  }
}
