import 'package:material_ui/material_ui.dart';

import '../quiz/personality.dart';
import '../theme.dart';

/// Round avatar with the person's initial, colored by their Personality Type.
class Avatar extends StatelessWidget {
  const Avatar({super.key, required this.name, required this.typeName, this.size = 44});

  final String name;
  final String typeName;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = colorForType(typeName);
    final initial = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color, color.withValues(alpha: 0.65)],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.7), width: 1.5),
      ),
      child: Text(
        initial,
        style: TextStyle(
          color: MozaicColors.ink,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.42,
        ),
      ),
    );
  }
}
