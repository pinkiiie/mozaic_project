import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Y2K futuristic backdrop supporting both Dark (Obsidian Chrome) & Light (Iridescent Pearl)
/// modes, custom user hex colors, and 6 selectable retro-futuristic pattern overlays.
class AuroraBackground extends StatelessWidget {
  const AuroraBackground({
    super.key,
    required this.child,
    this.glows = const [MozaicColors.violet, MozaicColors.orchid, MozaicColors.mint],
    this.pattern = 'stars',
    this.customBaseColor,
  });

  final Widget child;
  final List<Color> glows;
  final String pattern;
  final Color? customBaseColor;

  @override
  Widget build(BuildContext context) {
    final palette = MozaicPalette.of(context);
    final isDark = palette.isDark;
    final base = customBaseColor ?? palette.canvas;
    final c0 = glows.isNotEmpty ? glows[0] : MozaicColors.violet;
    final c1 = glows.length > 1 ? glows[1] : MozaicColors.orchid;
    final c2 = glows.length > 2 ? glows[2] : MozaicColors.mint;

    final glowAlpha = isDark ? 0.42 : 0.26;

    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  base,
                  Color.lerp(base, c0, isDark ? 0.10 : 0.08) ?? base,
                  Color.lerp(base, c1, isDark ? 0.08 : 0.06) ?? base,
                ],
              ),
            ),
          ),
        ),
        Positioned(top: -110, left: -80, child: _glow(c0, 320, glowAlpha)),
        Positioned(top: 200, right: -130, child: _glow(c1, 340, glowAlpha * 0.9)),
        Positioned(bottom: -130, left: -50, child: _glow(c2, 310, glowAlpha * 0.85)),
        if (pattern != 'minimal')
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _Y2kPatternPainter(
                  pattern: pattern,
                  accent: c0,
                  secondary: c1,
                  isDark: isDark,
                ),
              ),
            ),
          ),
        Positioned.fill(child: child),
      ],
    );
  }

  Widget _glow(Color color, double size, double alpha) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color.withValues(alpha: alpha), color.withValues(alpha: 0.0)],
          ),
        ),
      ),
    );
  }
}

class _Y2kPatternPainter extends CustomPainter {
  _Y2kPatternPainter({
    required this.pattern,
    required this.accent,
    required this.secondary,
    required this.isDark,
  });

  final String pattern;
  final Color accent;
  final Color secondary;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    switch (pattern) {
      case 'grid':
        _paintWireframeGrid(canvas, size);
      case 'scanlines':
        _paintScanlines(canvas, size);
      case 'dots':
        _paintDots(canvas, size);
      case 'stars':
        _paintOrbitStars(canvas, size);
      case 'aurora':
      default:
        _paintSubtleOrbitalRing(canvas, size);
    }
  }

  void _paintWireframeGrid(Canvas canvas, Size size) {
    final lineColor = (isDark ? Colors.white : accent).withValues(alpha: isDark ? 0.07 : 0.11);
    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 0.8;

    const step = 34.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    // Subtle Y2K perspective vanishing lines near bottom
    final horizonY = size.height * 0.72;
    final accentPaint = Paint()
      ..color = accent.withValues(alpha: isDark ? 0.16 : 0.14)
      ..strokeWidth = 1.0;
    canvas.drawLine(Offset(0, horizonY), Offset(size.width, horizonY), accentPaint);
    for (int i = -4; i <= 4; i++) {
      final topX = size.width * 0.5 + i * 44;
      final bottomX = size.width * 0.5 + i * 160;
      canvas.drawLine(Offset(topX, horizonY), Offset(bottomX, size.height), accentPaint);
    }
  }

  void _paintScanlines(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = (isDark ? Colors.black : accent).withValues(alpha: isDark ? 0.22 : 0.06)
      ..strokeWidth = 1.2;
    for (double y = 0; y < size.height; y += 4.5) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  void _paintDots(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = (isDark ? Colors.white : accent).withValues(alpha: isDark ? 0.10 : 0.14);
    const gap = 22.0;
    for (double x = 10; x < size.width; x += gap) {
      for (double y = 10; y < size.height; y += gap) {
        canvas.drawCircle(Offset(x, y), 1.1, paint);
      }
    }
  }

  void _paintOrbitStars(Canvas canvas, Size size) {
    _paintSubtleOrbitalRing(canvas, size);
    final starColor = (isDark ? Colors.white : accent).withValues(alpha: isDark ? 0.22 : 0.24);
    final paint = Paint()..color = starColor;

    final stars = [
      (Offset(size.width * 0.14, size.height * 0.11), 8.0),
      (Offset(size.width * 0.86, size.height * 0.16), 11.0),
      (Offset(size.width * 0.78, size.height * 0.42), 6.5),
      (Offset(size.width * 0.12, size.height * 0.62), 9.5),
      (Offset(size.width * 0.88, size.height * 0.78), 7.5),
      (Offset(size.width * 0.28, size.height * 0.88), 6.0),
    ];

    for (final (center, r) in stars) {
      _drawFourPointStar(canvas, center, r, paint);
    }
  }

  void _paintSubtleOrbitalRing(Canvas canvas, Size size) {
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = (isDark ? Colors.white : accent).withValues(alpha: isDark ? 0.08 : 0.12);

    canvas.save();
    canvas.translate(size.width * 0.82, size.height * 0.18);
    canvas.rotate(-0.35);
    canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 260, height: 84), ringPaint);
    canvas.restore();

    canvas.save();
    canvas.translate(size.width * 0.12, size.height * 0.76);
    canvas.rotate(0.42);
    canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 220, height: 70), ringPaint);
    canvas.restore();
  }

  void _drawFourPointStar(Canvas canvas, Offset c, double r, Paint paint) {
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _Y2kPatternPainter oldDelegate) {
    return oldDelegate.pattern != pattern ||
        oldDelegate.accent != accent ||
        oldDelegate.secondary != secondary ||
        oldDelegate.isDark != isDark;
  }
}

/// Reusable 4-point chrome star icon echoing the star above the 'i' in Mozaic's logo.
class Y2kStarMark extends StatelessWidget {
  const Y2kStarMark({super.key, this.size = 18, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? MozaicPalette.of(context).accent;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _StarPainter(c)),
    );
  }
}

class _StarPainter extends CustomPainter {
  _StarPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = math.min(cx, cy);
    final path = Path()
      ..moveTo(cx, cy - r)
      ..quadraticBezierTo(cx, cy, cx + r, cy)
      ..quadraticBezierTo(cx, cy, cx, cy + r)
      ..quadraticBezierTo(cx, cy, cx - r, cy)
      ..quadraticBezierTo(cx, cy, cx, cy - r)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _StarPainter oldDelegate) => oldDelegate.color != color;
}
