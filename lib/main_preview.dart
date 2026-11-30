import 'package:material_ui/material_ui.dart';

import 'screens/welcome_screen.dart';
import 'theme.dart';

/// Look-only mode: runs without a database.
/// Works: welcome screen, quiz, tie-break question and result screen.
/// Needs Supabase (use main.dart): sign-up, login, demo, Discover, Vibe Match, Profile.
void main() => runApp(const PreviewApp());

class PreviewApp extends StatelessWidget {
  const PreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mozaic preview',
      debugShowCheckedModeBanner: false,
      theme: MozaicTheme.dark,
      home: const WelcomeScreen(),
    );
  }
}
