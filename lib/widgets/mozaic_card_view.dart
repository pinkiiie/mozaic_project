import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../quiz/personality.dart';
import '../theme.dart';
import 'logo_image.dart';
import 'mosaic_tiles.dart';

/// The shareable "My Mozaic Card". (Drawn in code for now; the final card
/// designs can replace this later.)
class MozaicCardView extends StatelessWidget {
  const MozaicCardView({super.key, required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context) {
    final color = colorForType(profile.typeName);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withValues(alpha: 0.6), width: 1.4),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color.withValues(alpha: 0.45), MozaicColors.ink, MozaicColors.violet.withValues(alpha: 0.35)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const LogoImage.text(width: 150),
          const SizedBox(height: 18),
          const Text(
            'My Personality Type',
            style: TextStyle(color: MozaicColors.mint, fontWeight: FontWeight.w700, fontSize: 15),
          ),
          const SizedBox(height: 8),
          ShaderMask(
            shaderCallback: (rect) => const LinearGradient(
              colors: [MozaicColors.lavender, MozaicColors.mint, MozaicColors.orchid],
            ).createShader(rect),
            child: Text(
              profile.typeName,
              textAlign: TextAlign.center,
              style: MozaicTheme.display(36),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            descriptionForType(profile.typeName),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, height: 1.4),
          ),
          const SizedBox(height: 18),
          Center(child: MosaicTiles(scores: profile.scores, size: 22)),
          const SizedBox(height: 18),
          if (profile.interests.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                for (final i in profile.interests)
                  Chip(
                    label: Text(i),
                    visualDensity: VisualDensity.compact,
                    backgroundColor: color,
                    labelStyle: const TextStyle(color: MozaicColors.ink, fontWeight: FontWeight.w800),
                    side: BorderSide.none,
                  ),
              ],
            ),
          const SizedBox(height: 16),
          Text(
            '@${profile.username}',
            style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.white70),
          ),
        ],
      ),
    );
  }
}
