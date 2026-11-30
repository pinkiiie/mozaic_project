import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Dark background with soft holographic color glows.
/// Profiles can pass their own theme colors.
class AuroraBackground extends StatelessWidget {
  const AuroraBackground({
    super.key,
    required this.child,
    this.glows = const [MozaicColors.violet, MozaicColors.orchid, MozaicColors.mint],
  });

  final Widget child;
  final List<Color> glows;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(color: MozaicColors.ink),
        Positioned(top: -120, left: -80, child: _glow(glows[0], 320)),
        Positioned(top: 240, right: -150, child: _glow(glows[1], 340)),
        Positioned(bottom: -140, left: -60, child: _glow(glows[2], 300)),
        Positioned.fill(child: child),
      ],
    );
  }

  Widget _glow(Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color.withValues(alpha: 0.55), color.withValues(alpha: 0.0)],
        ),
      ),
    );
  }
}
