import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../data/media_gallery.dart';
import '../quiz/personality.dart';
import '../services/photo_upload.dart';
import '../theme.dart';

/// Customizable Y2K avatar supporting real uploaded user photos (b64:...),
/// curated gallery assets, 4 custom frame shapes (starRing, circle, squircle, hex),
/// custom accent ring, and real online dot.
class Avatar extends StatelessWidget {
  const Avatar({
    super.key,
    required this.name,
    required this.typeName,
    this.size = 44,
    this.mediaId = '',
    this.shape = 'circle',
    this.accentColor,
    this.showOnline = false,
  });

  final String name;
  final String typeName;
  final double size;
  final String mediaId;
  final String shape;
  final Color? accentColor;
  final bool showOnline;

  @override
  Widget build(BuildContext context) {
    final p = MozaicPalette.of(context);
    final color = accentColor ?? colorForType(typeName);
    final initial = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
    final uploadedBytes = decodeUploadedMedia(mediaId);
    final media = uploadedBytes == null && mediaId.isNotEmpty ? mediaById(mediaId) : null;

    Widget inner;
    if (uploadedBytes != null) {
      inner = Image.memory(
        uploadedBytes,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _monogram(color, initial),
      );
    } else if (media != null && media.assetPath != null) {
      inner = Image.asset(
        media.assetPath!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _monogram(color, initial),
      );
    } else {
      inner = _monogram(color, initial);
    }

    Widget framed;
    switch (shape) {
      case 'squircle':
        framed = Container(
          width: size,
          height: size,
          padding: const EdgeInsets.all(2.2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(size * 0.28),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [color, Colors.white.withValues(alpha: 0.85), MozaicColors.mint],
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(size * 0.24),
            child: inner,
          ),
        );
      case 'hex':
        framed = ClipPath(
          clipper: _HexClipper(),
          child: Container(
            width: size,
            height: size,
            padding: const EdgeInsets.all(2.5),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [color, MozaicColors.iceCyan],
              ),
            ),
            child: ClipPath(clipper: _HexClipper(), child: inner),
          ),
        );
      case 'starRing':
        framed = Container(
          width: size,
          height: size,
          padding: const EdgeInsets.all(2.8),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: SweepGradient(
              colors: [color, Colors.white, MozaicColors.mint, MozaicColors.orchid, color],
            ),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: p.isDark ? 0.42 : 0.28),
                blurRadius: 12,
              ),
            ],
          ),
          child: Container(
            padding: const EdgeInsets.all(1.5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: p.canvas,
            ),
            child: ClipOval(child: inner),
          ),
        );
      case 'circle':
      default:
        framed = Container(
          width: size,
          height: size,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: color.withValues(alpha: 0.85), width: 1.8),
          ),
          child: ClipOval(child: inner),
        );
    }

    if (!showOnline) return framed;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        framed,
        Positioned(
          right: 0,
          bottom: 0,
          child: Container(
            width: (size * 0.27).clamp(10.0, 16.0),
            height: (size * 0.27).clamp(10.0, 16.0),
            decoration: BoxDecoration(
              color: const Color(0xFF28E090),
              shape: BoxShape.circle,
              border: Border.all(color: p.canvas, width: 2),
            ),
          ),
        ),
      ],
    );
  }

  Widget _monogram(Color color, String initial) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color, Color.lerp(color, MozaicColors.violet, 0.4)!],
        ),
      ),
      child: Text(
        initial,
        style: ProfileFonts.display(
          'audiowide',
          size * 0.38,
          color: MozaicColors.contrastOn(color),
        ),
      ),
    );
  }
}

class _HexClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = math.min(cx, cy);
    final path = Path();
    for (int i = 0; i < 6; i++) {
      final angle = (math.pi / 3) * i - math.pi / 6;
      final x = cx + r * math.cos(angle);
      final y = cy + r * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    return path..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
