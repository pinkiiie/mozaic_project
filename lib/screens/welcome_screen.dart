import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import '../theme.dart';
import '../widgets/aurora_background.dart';
import '../widgets/glass_card.dart';
import '../widgets/logo_image.dart';
import '../widgets/mozaic_buttons.dart';
import 'login_screen.dart';
import 'quiz_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AuroraBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 8),
                    const LogoImage.full(width: 360),
                    const SizedBox(height: 24),
                    GlassCard(
                      child: Column(
                        children: [
                          Text(
                            'Discover your Personality Type',
                            textAlign: TextAlign.center,
                            style: MozaicTheme.display(22),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Answer 15 quick questions, get your My Mozaic Card '
                            'and meet people who share your vibe.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16, height: 1.4),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: PrimaryButton(
                        label: 'Take the quiz',
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const QuizScreen()),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: SecondaryButton(
                        label: 'Log in',
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const LoginScreen()),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextButton(
                      onPressed: store.enterDemo,
                      child: const Text('Try the demo'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
