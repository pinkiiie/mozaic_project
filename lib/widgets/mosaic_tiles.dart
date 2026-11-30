import 'package:material_ui/material_ui.dart';

import '../quiz/personality.dart';

/// One colored tile per answer, grouped by color.
class MosaicTiles extends StatelessWidget {
  const MosaicTiles({super.key, required this.scores, this.size = 40});

  final Map<Trait, int> scores;
  final double size;

  @override
  Widget build(BuildContext context) {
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
              color: c,
              borderRadius: BorderRadius.circular(size / 4),
              border: Border.all(color: Colors.white.withValues(alpha: 0.6)),
            ),
          ),
      ],
    );
  }
}
