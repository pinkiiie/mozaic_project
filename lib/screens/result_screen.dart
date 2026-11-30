import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../quiz/personality.dart';
import '../theme.dart';
import '../widgets/aurora_background.dart';
import '../widgets/glass_card.dart';
import '../widgets/mosaic_tiles.dart';
import '../widgets/mozaic_buttons.dart';
import '../widgets/y2k_visuals.dart';
import 'quiz_screen.dart';
import 'sign_up_screen.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key, required this.scores});

  final Map<Trait, int> scores;

  @override
  Widget build(BuildContext context) {
    final pal = MozaicPalette.of(context);
    final ranked = rankTraits(scores);
    final top = [ranked[0], ranked[1]];
    final type = typeFor(top[0], top[1]);

    return Scaffold(
      body: AuroraBackground(
        pattern: 'stars',
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Align(
                      alignment: Alignment.centerRight,
                      child: ThemeModeButton(compact: true),
                    ),
                    const SizedBox(height: 10),
                    GlassCard(
                      cardStyle: 'window',
                      windowTitle: 'RESULT // PERSONALITY TYPE',
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 26),
                      child: Column(
                        children: [
                          Text(
                            'MY PERSONALITY TYPE',
                            style: ProfileFonts.mono(
                              12,
                              color: MozaicColors.readableAccent(MozaicColors.mint, isDark: pal.isDark),
                              weight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 12),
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
                              style: MozaicTheme.display(38, color: Colors.white),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            type.description,
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16, height: 1.42, color: pal.text),
                          ),
                          const SizedBox(height: 18),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            alignment: WrapAlignment.center,
                            children: [
                              for (final t in top)
                                Chip(
                                  label: Text(t.label),
                                  backgroundColor: t.color,
                                  labelStyle: TextStyle(
                                    color: MozaicColors.contrastOn(t.color),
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
                          Text('Your mosaic', style: MozaicTheme.display(20, context: context)),
                          const SizedBox(height: 4),
                          Text(
                            'Each tile represents one of your answers.',
                            style: TextStyle(fontSize: 14, color: pal.textMuted),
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
                                    Text('${t.label} ${scores[t]}', style: TextStyle(color: pal.text)),
                                  ],
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    PrimaryButton(
                      label: 'Save my card & build my space',
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => SignUpScreen(scores: scores)),
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    SecondaryButton(
                      label: 'Copy result',
                      onPressed: () async {
                        await Clipboard.setData(
                          ClipboardData(text: "I got ${type.name} on Mozaic! ${type.description}"),
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Result copied to clipboard!')),
                          );
                        }
                      },
                    ),
                    const SizedBox(height: 6),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(builder: (_) => const QuizScreen()),
                        );
                      },
                      child: const Text('Retake quiz'),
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
