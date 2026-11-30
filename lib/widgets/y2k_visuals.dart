import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import '../data/media_gallery.dart';
import '../services/photo_upload.dart';
import '../theme.dart';

/// Quick Light / Dark theme toggle button styled as a sleek Y2K metallic control.
class ThemeModeButton extends StatelessWidget {
  const ThemeModeButton({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final p = MozaicPalette.of(context);
    final isDark = store.isDarkMode;
    return Tooltip(
      message: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
      child: Material(
        color: p.isDark
            ? Colors.white.withValues(alpha: 0.09)
            : Colors.white.withValues(alpha: 0.85),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: p.border, width: 1.1),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: store.toggleThemeMode,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 10 : 12,
              vertical: compact ? 8 : 8,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isDark ? Icons.wb_sunny_rounded : Icons.nightlight_round,
                  size: 17,
                  color: isDark ? MozaicColors.cream : MozaicColors.violetDeep,
                ),
                if (!compact) ...[
                  const SizedBox(width: 6),
                  Text(
                    isDark ? 'Light' : 'Dark',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: p.text,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Renders an uploaded device photo (`b64:...`), a bundled high-res editorial photograph,
/// or a procedural Y2K chrome art plate with zero broken-image risk.
class Y2kVisualFrame extends StatelessWidget {
  const Y2kVisualFrame({
    super.key,
    required this.mediaId,
    this.borderRadius = 18,
    this.height,
    this.fit = BoxFit.cover,
  });

  final String mediaId;
  final double borderRadius;
  final double? height;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    Widget child;
    final uploadedBytes = decodeUploadedMedia(mediaId);
    if (uploadedBytes != null) {
      child = Image.memory(
        uploadedBytes,
        fit: fit,
        width: double.infinity,
        height: height,
        gaplessPlayback: true,
        errorBuilder: (_, __, ___) => const _ProceduralY2kArt(
          id: 'art:pearl_holo',
          accent: MozaicColors.lavender,
          secondary: MozaicColors.mint,
          label: 'PHOTO',
        ),
      );
    } else {
      final item = mediaById(mediaId);
      child = (item != null && item.assetPath != null)
          ? Image.asset(
              item.assetPath!,
              fit: fit,
              width: double.infinity,
              height: height,
              errorBuilder: (_, __, ___) => _ProceduralY2kArt(
                id: mediaId,
                accent: item.accent,
                secondary: item.secondary,
                label: item.label,
              ),
            )
          : _ProceduralY2kArt(
              id: mediaId,
              accent: item?.accent ?? MozaicColors.lavender,
              secondary: item?.secondary ?? MozaicColors.mint,
              label: item?.label ?? 'MOZAIC',
            );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(
        width: double.infinity,
        height: height,
        child: child,
      ),
    );
  }
}

class _ProceduralY2kArt extends StatelessWidget {
  const _ProceduralY2kArt({
    required this.id,
    required this.accent,
    required this.secondary,
    required this.label,
  });

  final String id;
  final Color accent;
  final Color secondary;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(const Color(0xFF0A0D1E), accent, 0.35)!,
            Color.lerp(const Color(0xFF141830), secondary, 0.30)!,
            Color.lerp(const Color(0xFF080A14), accent, 0.22)!,
          ],
        ),
      ),
      child: CustomPaint(
        painter: _ArtPlatePainter(id: id, accent: accent, secondary: secondary),
        child: Align(
          alignment: Alignment.bottomLeft,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Text(
              label.toUpperCase(),
              style: ProfileFonts.mono(
                11,
                color: Colors.white.withValues(alpha: 0.78),
                weight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ArtPlatePainter extends CustomPainter {
  _ArtPlatePainter({required this.id, required this.accent, required this.secondary});

  final String id;
  final Color accent;
  final Color secondary;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final minDim = math.min(size.width, size.height);

    // Subtle grid backdrop
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = 0.8;
    for (double x = 0; x < size.width; x += 26) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += 26) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    if (id == 'art:minidisc_wave') {
      // Iridescent holographic CD / MiniDisc
      final r = minDim * 0.34;
      final discPaint = Paint()
        ..shader = SweepGradient(
          colors: [accent, Colors.white, secondary, accent.withValues(alpha: 0.8), accent],
        ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r));
      canvas.drawCircle(Offset(cx, cy), r, discPaint);
      canvas.drawCircle(
        Offset(cx, cy),
        r * 0.28,
        Paint()..color = const Color(0xFF0C0F20),
      );
      canvas.drawCircle(
        Offset(cx, cy),
        r * 0.34,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = Colors.white.withValues(alpha: 0.7),
      );
    } else if (id == 'art:crt_pulse') {
      // Oscilloscope wave
      final wavePaint = Paint()
        ..color = accent
        ..strokeWidth = 2.4
        ..style = PaintingStyle.stroke;
      final path = Path();
      for (double x = 0; x <= size.width; x += 4) {
        final t = x / size.width * math.pi * 4;
        final y = cy + math.sin(t) * minDim * 0.18 * math.cos(t * 0.4);
        if (x == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(path, wavePaint);
    } else {
      // Y2K wireframe globe + tilted chrome orbit ring (matching Mozaic logo)
      final r = minDim * 0.28;
      final stroke = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = Colors.white.withValues(alpha: 0.55);
      canvas.drawCircle(Offset(cx, cy), r, stroke);
      for (final f in [0.35, 0.7]) {
        canvas.drawOval(
          Rect.fromCenter(center: Offset(cx, cy), width: r * 2 * f, height: r * 2),
          stroke,
        );
        canvas.drawOval(
          Rect.fromCenter(center: Offset(cx, cy), width: r * 2, height: r * 2 * f),
          stroke,
        );
      }
      canvas.save();
      canvas.translate(cx, cy);
      canvas.rotate(-0.38);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: r * 3.1, height: r * 0.9),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..shader = LinearGradient(colors: [accent, Colors.white, secondary])
              .createShader(Rect.fromCenter(center: Offset.zero, width: r * 3.1, height: r)),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ArtPlatePainter oldDelegate) =>
      oldDelegate.id != id || oldDelegate.accent != accent;
}

/// Custom graphic Y2K stamp sticker for Chats and Profile Guestbooks.
class Y2kStickerBadge extends StatelessWidget {
  const Y2kStickerBadge({super.key, required this.stickerId, this.compact = false});

  final String stickerId;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final s = stickerById(stickerId);
    final fg = MozaicColors.contrastOn(s.color);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 14,
        vertical: compact ? 6 : 10,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [s.color, Color.lerp(s.color, s.secondary, 0.45)!],
        ),
        borderRadius: BorderRadius.circular(compact ? 12 : 16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.8), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: s.color.withValues(alpha: 0.35),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(s.icon, size: compact ? 16 : 22, color: fg),
          SizedBox(width: compact ? 6 : 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                s.label,
                style: ProfileFonts.display('orbitron', compact ? 10 : 13, color: fg),
              ),
              if (!compact)
                Text(
                  s.sublabel,
                  style: ProfileFonts.mono(9, color: fg.withValues(alpha: 0.78)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Full-freedom HSV + Hex color picker sheet so users can pick ANY color on earth.
Future<Color?> showMozaicColorPicker(
  BuildContext context, {
  required String title,
  required Color initialColor,
  bool allowClear = false,
}) {
  return showModalBottomSheet<Color?>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _ColorPickerSheet(
      title: title,
      initialColor: initialColor,
      allowClear: allowClear,
    ),
  );
}

class _ColorPickerSheet extends StatefulWidget {
  const _ColorPickerSheet({
    required this.title,
    required this.initialColor,
    required this.allowClear,
  });

  final String title;
  final Color initialColor;
  final bool allowClear;

  @override
  State<_ColorPickerSheet> createState() => _ColorPickerSheetState();
}

class _ColorPickerSheetState extends State<_ColorPickerSheet> {
  late HSVColor _hsv;
  late TextEditingController _hexCtrl;

  static const _quickSwatches = <Color>[
    Color(0xFFB39EF7),
    Color(0xFF726AFF),
    Color(0xFF96FEE2),
    Color(0xFF4CE0FF),
    Color(0xFFD574F1),
    Color(0xFFFF75B5),
    Color(0xFFC8FF47),
    Color(0xFFFF9E64),
    Color(0xFFF1FCD4),
    Color(0xFFFF5E7E),
    Color(0xFF2E8BFF),
    Color(0xFF0E1124),
  ];

  @override
  void initState() {
    super.initState();
    _hsv = HSVColor.fromColor(widget.initialColor);
    _hexCtrl = TextEditingController(text: _toHex(widget.initialColor));
  }

  @override
  void dispose() {
    _hexCtrl.dispose();
    super.dispose();
  }

  String _toHex(Color c) {
    final r = (c.r * 255).round().toRadixString(16).padLeft(2, '0');
    final g = (c.g * 255).round().toRadixString(16).padLeft(2, '0');
    final b = (c.b * 255).round().toRadixString(16).padLeft(2, '0');
    return '#${(r + g + b).toUpperCase()}';
  }

  void _setHsv(HSVColor next) {
    setState(() {
      _hsv = next;
      _hexCtrl.text = _toHex(next.toColor());
    });
  }

  void _parseHex(String raw) {
    final cleaned = raw.replaceAll('#', '').trim();
    if (cleaned.length == 6) {
      final v = int.tryParse('FF$cleaned', radix: 16);
      if (v != null) {
        setState(() => _hsv = HSVColor.fromColor(Color(v)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = MozaicPalette.of(context);
    final current = _hsv.toColor();

    return Container(
      padding: EdgeInsets.fromLTRB(20, 14, 20, MediaQuery.of(context).viewInsets.bottom + 24),
      decoration: BoxDecoration(
        color: p.surfaceElevated,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(top: BorderSide(color: p.borderStrong, width: 1.4)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: p.borderStrong,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: current,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.borderStrong, width: 1.5),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(widget.title, style: MozaicTheme.display(18, context: context)),
              ),
              SizedBox(
                width: 108,
                child: TextField(
                  controller: _hexCtrl,
                  onChanged: _parseHex,
                  style: ProfileFonts.mono(13, color: p.text),
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                    filled: true,
                    fillColor: p.isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.05),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: p.border),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          // Hue rainbow slider
          Text('Hue', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: p.textMuted)),
          const SizedBox(height: 6),
          Container(
            height: 22,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: const LinearGradient(
                colors: [
                  Color(0xFFFF0000),
                  Color(0xFFFFFF00),
                  Color(0xFF00FF00),
                  Color(0xFF00FFFF),
                  Color(0xFF0000FF),
                  Color(0xFFFF00FF),
                  Color(0xFFFF0000),
                ],
              ),
            ),
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 22,
                activeTrackColor: Colors.transparent,
                inactiveTrackColor: Colors.transparent,
                thumbColor: Colors.white,
                overlayShape: SliderComponentShape.noOverlay,
              ),
              child: Slider(
                value: _hsv.hue,
                min: 0,
                max: 360,
                onChanged: (v) => _setHsv(_hsv.withHue(v)),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Saturation',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: p.textMuted)),
                    Slider(
                      value: _hsv.saturation,
                      activeColor: current,
                      onChanged: (v) => _setHsv(_hsv.withSaturation(v)),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Brightness',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: p.textMuted)),
                    Slider(
                      value: _hsv.value,
                      activeColor: current,
                      onChanged: (v) => _setHsv(_hsv.withValue(v)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final swatch in _quickSwatches)
                GestureDetector(
                  onTap: () => _setHsv(HSVColor.fromColor(swatch)),
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: swatch,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: current.toARGB32() == swatch.toARGB32() ? p.text : p.border,
                        width: current.toARGB32() == swatch.toARGB32() ? 2.4 : 1.1,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              if (widget.allowClear)
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(const Color(0x00000000)),
                    child: const Text('Use Theme Auto'),
                  ),
                ),
              if (widget.allowClear) const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: current,
                    foregroundColor: MozaicColors.contrastOn(current),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () => Navigator.of(context).pop(current),
                  child: const Text('Apply Color', style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Optional MySpace-inspired scrolling Y2K marquee ticker for custom profiles.
class Y2kMarqueeStrip extends StatefulWidget {
  const Y2kMarqueeStrip({
    super.key,
    required this.text,
    required this.accent,
    required this.secondary,
  });

  final String text;
  final Color accent;
  final Color secondary;

  @override
  State<Y2kMarqueeStrip> createState() => _Y2kMarqueeStripState();
}

class _Y2kMarqueeStripState extends State<Y2kMarqueeStrip> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 16))..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = MozaicPalette.of(context);
    final readable = MozaicColors.readableAccent(widget.accent, isDark: p.isDark);
    final repeated = '${widget.text.trim()}   ✦   ${widget.text.trim()}   ✦   ${widget.text.trim()}   ✦   ';

    return Container(
      height: 30,
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        gradient: LinearGradient(
          colors: [
            widget.accent.withValues(alpha: p.isDark ? 0.20 : 0.14),
            widget.secondary.withValues(alpha: p.isDark ? 0.16 : 0.12),
          ],
        ),
        border: Border.all(color: widget.accent.withValues(alpha: 0.45), width: 1),
      ),
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, child) => FractionalTranslation(
          translation: Offset(-_ctrl.value * 0.5, 0),
          child: child,
        ),
        child: OverflowBox(
          maxWidth: double.infinity,
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              repeated,
              maxLines: 1,
              softWrap: false,
              style: ProfileFonts.mono(11.5, color: readable, weight: FontWeight.w700),
            ),
          ),
        ),
      ),
    );
  }
}
