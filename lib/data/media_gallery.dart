import 'package:material_ui/material_ui.dart';

/// Represents either a bundled high-res photography asset or a procedural Y2K art plate.
class GalleryMedia {
  const GalleryMedia({
    required this.id,
    required this.label,
    required this.vibeTag,
    required this.accent,
    required this.secondary,
    this.assetPath,
  });

  final String id;
  final String label;
  final String vibeTag;
  final Color accent;
  final Color secondary;
  final String? assetPath;

  bool get isPhoto => assetPath != null;
}

/// Exact paths to our 6 generated high-res Y2K photography assets + 6 procedural chrome art plates.
const galleryMediaItems = <GalleryMedia>[
  GalleryMedia(
    id: 'photo_minidisc',
    label: 'MD-80 Mixtapes',
    vibeTag: 'analog audio',
    accent: Color(0xFFB39EF7),
    secondary: Color(0xFF8BE8FF),
    assetPath: 'assets/y2k_vinyl_chrome_1796050987530.jpg',
  ),
  GalleryMedia(
    id: 'photo_night_rain',
    label: 'Twilight Reflections',
    vibeTag: '35mm night',
    accent: Color(0xFF7DE8FF),
    secondary: Color(0xFFD574F1),
    assetPath: 'assets/y2k_night_city_1796050987463.jpg',
  ),
  GalleryMedia(
    id: 'photo_chrome_fit',
    label: 'Liquid Silver Fit',
    vibeTag: 'y2k archive',
    accent: Color(0xFFD8DFF2),
    secondary: Color(0xFFC47BFF),
    assetPath: 'assets/y2k_chrome_fashion_1796050990580.jpg',
  ),
  GalleryMedia(
    id: 'photo_synth_desk',
    label: '3AM Synth Patch',
    vibeTag: 'modular glow',
    accent: Color(0xFF96FEE2),
    secondary: Color(0xFF726AFF),
    assetPath: 'assets/y2k_synth_studio_1796050990043.jpg',
  ),
  GalleryMedia(
    id: 'photo_glass_atrium',
    label: 'Blue Hour Atrium',
    vibeTag: 'frutiger glass',
    accent: Color(0xFF7EA6FF),
    secondary: Color(0xFFFFB8E6),
    assetPath: 'assets/y2k_glass_pavilion_1796050991374.jpg',
  ),
  GalleryMedia(
    id: 'photo_digicam_matcha',
    label: 'PowerShot & Matcha',
    vibeTag: 'daylight chrome',
    accent: Color(0xFF8BE8C2),
    secondary: Color(0xFFD8DFF2),
    assetPath: 'assets/y2k_digicam_cafe_1796050992655.jpg',
  ),
  // Procedural Y2K chrome graphic art plates (for extra variety beyond photography)
  GalleryMedia(
    id: 'art:orbit_prism',
    label: 'Orbit Wireframe',
    vibeTag: 'cyber globe',
    accent: Color(0xFF726AFF),
    secondary: Color(0xFF96FEE2),
  ),
  GalleryMedia(
    id: 'art:chrome_grid',
    label: 'Horizon Grid 2000',
    vibeTag: 'retro vector',
    accent: Color(0xFF4CE0FF),
    secondary: Color(0xFFD574F1),
  ),
  GalleryMedia(
    id: 'art:minidisc_wave',
    label: 'Hologram CD',
    vibeTag: 'iridescent disc',
    accent: Color(0xFFD574F1),
    secondary: Color(0xFF8BE8FF),
  ),
  GalleryMedia(
    id: 'art:crt_pulse',
    label: 'Oscilloscope Wave',
    vibeTag: 'phosphor crt',
    accent: Color(0xFF66FFCC),
    secondary: Color(0xFF2E8BFF),
  ),
  GalleryMedia(
    id: 'art:pearl_holo',
    label: 'Iridescent Pearl',
    vibeTag: 'chrome sheen',
    accent: Color(0xFFB39EF7),
    secondary: Color(0xFFF1FCD4),
  ),
  GalleryMedia(
    id: 'art:sunset_chrome',
    label: 'Solar Flare Y2K',
    vibeTag: 'warm metallic',
    accent: Color(0xFFFF7A9E),
    secondary: Color(0xFFFFC57A),
  ),
];

GalleryMedia? mediaById(String id) {
  for (final m in galleryMediaItems) {
    if (m.id == id || m.assetPath == id) return m;
  }
  return null;
}

/// Curated Y2K graphic stickers for Chat & Profile Guestbooks.
class Y2kSticker {
  const Y2kSticker({
    required this.id,
    required this.label,
    required this.sublabel,
    required this.color,
    required this.secondary,
    required this.icon,
  });

  final String id;
  final String label;
  final String sublabel;
  final Color color;
  final Color secondary;
  final IconData icon;
}

const y2kStickers = <Y2kSticker>[
  Y2kSticker(
    id: 'approved',
    label: 'VIBE PASSED',
    sublabel: '100% CERTIFIED',
    color: Color(0xFF96FEE2),
    secondary: Color(0xFF5347E8),
    icon: Icons.verified_rounded,
  ),
  Y2kSticker(
    id: 'on_repeat',
    label: 'ON REPEAT',
    sublabel: 'NO SKIPS',
    color: Color(0xFFB39EF7),
    secondary: Color(0xFF8BE8FF),
    icon: Icons.album_rounded,
  ),
  Y2kSticker(
    id: 'main_char',
    label: 'MAIN EVENT',
    sublabel: 'CHROME ERA',
    color: Color(0xFFD574F1),
    secondary: Color(0xFFFFB8E6),
    icon: Icons.auto_awesome_rounded,
  ),
  Y2kSticker(
    id: 'late_night',
    label: '3AM SIGNAL',
    sublabel: 'STILL AWAKE',
    color: Color(0xFF4CE0FF),
    secondary: Color(0xFF726AFF),
    icon: Icons.nightlight_round,
  ),
  Y2kSticker(
    id: 'iconic',
    label: 'PURE GOLD',
    sublabel: 'SAVED TO ARCHIVE',
    color: Color(0xFFF1FCD4),
    secondary: Color(0xFFFF9E7D),
    icon: Icons.star_rounded,
  ),
  Y2kSticker(
    id: 'brb',
    label: 'AFK // BRB',
    sublabel: 'TOUCHING GRASS',
    color: Color(0xFF7BE8C4),
    secondary: Color(0xFF4CA8FF),
    icon: Icons.bolt_rounded,
  ),
];

Y2kSticker stickerById(String id) {
  return y2kStickers.firstWhere((s) => s.id == id, orElse: () => y2kStickers.first);
}
