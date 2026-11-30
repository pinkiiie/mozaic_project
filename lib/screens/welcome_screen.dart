import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import '../theme.dart';
import '../widgets/aurora_background.dart';
import '../widgets/glass_card.dart';
import '../widgets/logo_image.dart';
import '../widgets/mozaic_buttons.dart';
import '../widgets/y2k_visuals.dart';
import 'login_screen.dart';
import 'quiz_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pal = MozaicPalette.of(context);
    return Scaffold(
      body: AuroraBackground(
        pattern: 'stars',
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Align(
                      alignment: Alignment.centerRight,
                      child: ThemeModeButton(),
                    ),
                    const SizedBox(height: 10),
                    const LogoImage.full(width: 340),
                    const SizedBox(height: 22),
                    GlassCard(
                      cardStyle: 'window',
                      windowTitle: 'MOZAIC_OS // V2.000',
                      child: Column(
                        children: [
                          Text(
                            'Your MySpace-freedom social universe.',
                            textAlign: TextAlign.center,
                            style: MozaicTheme.display(22, context: context),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Take the 15-question vibe quiz, build a 100% custom profile with your own 5-color hex palette, fonts, photo scrapbooks & Spotify playlist — zero reels, pure culture.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 15, height: 1.45, color: pal.textMuted),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      child: PrimaryButton(
                        label: 'Take the vibe quiz',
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
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: store.enterDemo,
                      icon: const Icon(Icons.auto_awesome_rounded, size: 17),
                      label: const Text(
                        'Jump straight into the live demo',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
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
