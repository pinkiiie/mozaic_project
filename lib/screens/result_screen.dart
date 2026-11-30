import 'package:material_ui/material_ui.dart';

import '../quiz/personality.dart';
import '../theme.dart';
import '../widgets/aurora_background.dart';
import '../widgets/glass_card.dart';
import '../widgets/mosaic_tiles.dart';
import '../widgets/mozaic_buttons.dart';
import 'quiz_screen.dart';
import 'sign_up_screen.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key, required this.scores});

  final Map<Trait, int> scores;

  @override
  Widget build(BuildContext context) {
    final ranked = rankTraits(scores);
    final top = [ranked[0], ranked[1]];
    final type = typeFor(top[0], top[1]);

    return Scaffold(
      body: AuroraBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    GlassCard(
                      padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
                      child: Column(
                        children: [
                          const Text(
                            'My Personality Type',
                            style: TextStyle(
                              color: MozaicColors.mint,
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 14),
                          ShaderMask(
                            shaderCallback: (rect) => const LinearGradient(
                              colors: [
                                MozaicColors.lavender,
                                MozaicColors.mint,
                                MozaicColors.orchid,
                              ],
                            ).createShader(rect),
                            child: Text(
                              type.name,
                              textAlign: TextAlign.center,
                              style: MozaicTheme.display(40),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            type.description,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 17, height: 1.4),
                          ),
                          const SizedBox(height: 20),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            alignment: WrapAlignment.center,
                            children: [
                              for (final t in top)
                                Chip(
                                  label: Text(t.label),
                                  backgroundColor: t.color,
                                  labelStyle: const TextStyle(
                                    color: MozaicColors.ink,
                                    fontWeight: FontWeight.w800,
                                  ),
                                  side: BorderSide.none,
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Your mosaic', style: MozaicTheme.display(20)),
                          const SizedBox(height: 6),
                          const Text(
                            'Each tile is one of your answers.',
                            style: TextStyle(fontSize: 15),
                          ),
                          const SizedBox(height: 16),
                          MosaicTiles(scores: scores),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 14,
                            runSpacing: 8,
                            children: [
                              for (final t in Trait.values)
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 12,
                                      height: 12,
                                      decoration: BoxDecoration(
                                        color: t.color,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text('${t.label} ${scores[t]}'),
                                  ],
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    PrimaryButton(
                      label: 'Save my card and create my profile',
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => SignUpScreen(scores: scores)),
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    SecondaryButton(
                      label: 'Share my card',
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Sharing the card comes in the next step.'),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 6),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(builder: (_) => const QuizScreen()),
                        );
                      },
                      child: const Text('Try again'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
                      child: const Text('Back to start'),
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
