import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'aurora_background.dart';

/// Responsive Y2K backdrop + SafeArea container supporting full custom profile themes.
class TabScaffold extends StatelessWidget {
  const TabScaffold({
    super.key,
    required this.child,
    this.glows,
    this.pattern = 'stars',
    this.customBaseColor,
    this.maxWidth = 680,
  });

  final Widget child;
  final List<Color>? glows;
  final String pattern;
  final Color? customBaseColor;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final content = SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      ),
    );
    return AuroraBackground(
      glows: glows ?? const [MozaicColors.violet, MozaicColors.orchid, MozaicColors.mint],
      pattern: pattern,
      customBaseColor: customBaseColor,
      child: content,
    );
  }
}
