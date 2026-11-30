import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../quiz/personality.dart';
import '../theme.dart';
import 'aurora_background.dart';
import 'logo_image.dart';
import 'mosaic_tiles.dart';

/// Collectible holographic Y2K "My Mozaic Card" styled like an iridescent 2000s ID card.
class MozaicCardView extends StatelessWidget {
  const MozaicCardView({super.key, required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context) {
    final accent = profile.style.accent;
    final secondary = profile.style.secondary;
    final p = MozaicPalette.of(context);
    final isDark = p.isDark;
    final bgTop = isDark
        ? Color.lerp(const Color(0xFF0E1226), accent, 0.34)!
        : Color.lerp(Colors.white, accent, 0.22)!;
    final bgMid = isDark ? const Color(0xFF090C19) : const Color(0xFFF6F8FF);
    final bgBot = isDark
        ? Color.lerp(const Color(0xFF0E1226), secondary, 0.28)!
        : Color.lerp(Colors.white, secondary, 0.22)!;
    final fg = isDark ? Colors.white : MozaicColors.lightInk;
    final fgMuted = isDark ? Colors.white70 : MozaicColors.lightSlate;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.55) : accent.withValues(alpha: 0.6),
          width: 1.5,
        ),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [bgTop, bgMid, bgBot],
        ),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: isDark ? 0.28 : 0.22),
            blurRadius: 28,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const LogoImage.text(width: 112),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Y2kStarMark(size: 14, color: accent),
                  const SizedBox(width: 6),
                  Text(
                    'ID CARD',
                    style: ProfileFonts.mono(11, color: fgMuted, weight: FontWeight.w700),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'PERSONALITY ARCHETYPE',
            style: ProfileFonts.mono(
              11,
              color: MozaicColors.readableAccent(secondary, isDark: isDark),
              weight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          ShaderMask(
            shaderCallback: (rect) => LinearGradient(
              colors: isDark
                  ? [accent, Colors.white, secondary]
                  : [
                      MozaicColors.readableAccent(accent, isDark: false),
                      MozaicColors.violetDeep,
                      MozaicColors.readableAccent(secondary, isDark: false),
                    ],
            ).createShader(rect),
            child: Text(
              profile.typeName,
              textAlign: TextAlign.center,
              style: ProfileFonts.display(profile.style.displayFont, 32, color: Colors.white),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            descriptionForType(profile.typeName),
            textAlign: TextAlign.center,
            style: ProfileFonts.body(profile.style.bodyFont, 14.5, color: fgMuted, height: 1.4),
          ),
          const SizedBox(height: 18),
          Center(child: MosaicTiles(scores: profile.scores, size: 22)),
          if (profile.anthem != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: accent.withValues(alpha: 0.35)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.album_rounded, size: 16, color: accent),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      '${profile.anthem!.title} — ${profile.anthem!.artist}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: fg),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          if (profile.interests.isNotEmpty)
            Text(
              profile.interests.join('  ·  '),
              textAlign: TextAlign.center,
              style: ProfileFonts.mono(11.5, color: fgMuted),
            ),
          const SizedBox(height: 14),
          Divider(color: p.border),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '@${profile.username}',
                style: ProfileFonts.mono(12, color: fg, weight: FontWeight.w700),
              ),
              if (profile.city.trim().isNotEmpty)
                Text(
                  profile.city,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: fgMuted),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
