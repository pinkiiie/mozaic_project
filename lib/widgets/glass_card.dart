import 'dart:ui';

import 'package:material_ui/material_ui.dart';

/// Translucent "glass" card used across the app.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.radius = 24,
    this.onTap,
    this.highlighted = false,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final VoidCallback? onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final borderColor = Colors.white.withValues(alpha: highlighted ? 0.9 : 0.25);
    final fillColor = Colors.white.withValues(alpha: highlighted ? 0.20 : 0.08);

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Material(
          color: fillColor,
          child: InkWell(
            onTap: onTap,
            child: Container(
              padding: padding,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(radius),
                border: Border.all(color: borderColor, width: 1.2),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
