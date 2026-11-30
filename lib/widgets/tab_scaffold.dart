import 'package:material_ui/material_ui.dart';

import 'aurora_background.dart';

/// Background + safe area + a column that is never wider than a phone.
class TabScaffold extends StatelessWidget {
  const TabScaffold({super.key, required this.child, this.glows});

  final Widget child;
  final List<Color>? glows;

  @override
  Widget build(BuildContext context) {
    final content = SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: child,
        ),
      ),
    );
    return glows == null
        ? AuroraBackground(child: content)
        : AuroraBackground(glows: glows!, child: content);
  }
}
