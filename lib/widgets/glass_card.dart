import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Multi-style Y2K container supporting Frosted Chrome, Y2K OS Window titlebars,
/// Sharp Cyber frames, and Sticker Pop cards across both Dark and Light modes.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.radius = 22,
    this.onTap,
    this.highlighted = false,
    this.cardStyle = 'chrome', // 'chrome' | 'window' | 'cyber' | 'sticker'
    this.windowTitle,
    this.accentColor,
    this.opacityOverride,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final VoidCallback? onTap;
  final bool highlighted;
  final String cardStyle;
  final String? windowTitle;
  final Color? accentColor;
  final double? opacityOverride;

  @override
  Widget build(BuildContext context) {
    final p = MozaicPalette.of(context);
    final isDark = p.isDark;
    final accent = accentColor ?? p.accent;
    final effectiveRadius = cardStyle == 'cyber' ? (radius.clamp(4.0, 12.0)) : radius;

    if (cardStyle == 'sticker') {
      final fill = isDark ? MozaicColors.deepNavy : Colors.white;
      final border = highlighted ? accent : (isDark ? accent.withValues(alpha: 0.78) : MozaicColors.lightInk);
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(effectiveRadius),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(effectiveRadius),
              border: Border.all(color: border, width: 1.8),
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: isDark ? 0.35 : 0.45),
                  offset: const Offset(4, 4),
                  blurRadius: 0,
                ),
              ],
            ),
            child: child,
          ),
        ),
      );
    }

    if (cardStyle == 'window') {
      final fill = isDark
          ? MozaicColors.deepNavy.withValues(alpha: 0.86)
          : Colors.white.withValues(alpha: 0.90);
      final border = accent.withValues(alpha: isDark ? 0.65 : 0.75);
      return ClipRRect(
        borderRadius: BorderRadius.circular(effectiveRadius),
        child: Container(
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(effectiveRadius),
            border: Border.all(color: border, width: 1.4),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: isDark ? 0.14 : 0.12),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      accent.withValues(alpha: isDark ? 0.35 : 0.25),
                      accent.withValues(alpha: isDark ? 0.12 : 0.08),
                    ],
                  ),
                  border: Border(bottom: BorderSide(color: border.withValues(alpha: 0.6), width: 1)),
                ),
                child: Row(
                  children: [
                    _windowDot(accent),
                    const SizedBox(width: 5),
                    _windowDot(p.secondary),
                    const SizedBox(width: 5),
                    _windowDot(p.textSubtle.withValues(alpha: 0.5)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        (windowTitle ?? 'mozaic.sys').toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: ProfileFonts.mono(
                          11,
                          color: isDark ? Colors.white.withValues(alpha: 0.9) : MozaicColors.lightInk,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Icon(Icons.minimize_rounded, size: 13, color: p.textMuted),
                    const SizedBox(width: 4),
                    Icon(Icons.crop_square_rounded, size: 12, color: p.textMuted),
                  ],
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onTap,
                  child: Padding(padding: padding, child: child),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Default 'chrome' frosted iridescent glass OR 'cyber' sharp metallic frame
    final baseAlpha = opacityOverride ?? (isDark ? (highlighted ? 0.20 : 0.09) : (highlighted ? 0.94 : 0.80));
    final fillColor = isDark
        ? Color.lerp(Colors.white, accent, 0.14)!.withValues(alpha: baseAlpha.clamp(0.05, 0.85))
        : Colors.white.withValues(alpha: (0.68 + baseAlpha * 0.3).clamp(0.68, 0.96));
    final borderColor = highlighted
        ? accent
        : (cardStyle == 'cyber'
            ? accent.withValues(alpha: isDark ? 0.55 : 0.50)
            : (isDark ? const Color(0x42D5DFFF) : const Color(0x668C99C7)));

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(effectiveRadius),
        boxShadow: isDark
            ? [
                if (highlighted || cardStyle == 'cyber')
                  BoxShadow(
                    color: accent.withValues(alpha: 0.16),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
              ]
            : [
                BoxShadow(
                  color: const Color(0x181B224A),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(effectiveRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Material(
            color: fillColor,
            child: InkWell(
              onTap: onTap,
              child: Container(
                padding: padding,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(effectiveRadius),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isDark
                        ? [
                            Colors.white.withValues(alpha: 0.07),
                            Colors.transparent,
                            accent.withValues(alpha: 0.05),
                          ]
                        : [
                            Colors.white.withValues(alpha: 0.55),
                            Colors.white.withValues(alpha: 0.12),
                            accent.withValues(alpha: 0.05),
                          ],
                  ),
                  border: Border.all(
                    color: borderColor,
                    width: highlighted || cardStyle == 'cyber' ? 1.5 : 1.1,
                  ),
                ),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _windowDot(Color c) => Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: c, shape: BoxShape.circle),
      );
}
