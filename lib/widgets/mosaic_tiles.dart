import 'package:material_ui/material_ui.dart';

import '../quiz/personality.dart';
import '../theme.dart';

/// One beveled iridescent tile per quiz answer, grouped by trait color.
class MosaicTiles extends StatelessWidget {
  const MosaicTiles({super.key, required this.scores, this.size = 34});

  final Map<Trait, int> scores;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = MozaicPalette.of(context);
    final ranked = rankTraits(scores);
    final colors = <Color>[
      for (final t in ranked)
        for (var i = 0; i < (scores[t] ?? 0); i++) t.color,
    ];
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final c in colors)
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.lerp(c, Colors.white, 0.28) ?? c,
                  c,
                ],
              ),
              borderRadius: BorderRadius.circular(size / 4),
              border: Border.all(
                color: p.isDark
                    ? Colors.white.withValues(alpha: 0.65)
                    : MozaicColors.lightInk.withValues(alpha: 0.18),
                width: 1.1,
              ),
              boxShadow: [
                BoxShadow(
                  color: c.withValues(alpha: p.isDark ? 0.30 : 0.24),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
