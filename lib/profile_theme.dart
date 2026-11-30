import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// Quick starter vibe presets for the Profile Studio — users can tweak every
/// single hex color, pattern, font, frame style, and radius freely afterwards.
class ProfileStarterPreset {
  const ProfileStarterPreset({
    required this.id,
    required this.name,
    required this.accent,
    required this.secondary,
    required this.pattern,
    required this.cardStyle,
    required this.displayFont,
    required this.bodyFont,
  });

  final String id;
  final String name;
  final Color accent;
  final Color secondary;
  final String pattern;
  final String cardStyle;
  final String displayFont;
  final String bodyFont;
}

const profileStarterPresets = <ProfileStarterPreset>[
  ProfileStarterPreset(
    id: 'chrome_holo',
    name: 'Iridescent Chrome',
    accent: MozaicColors.lavender,
    secondary: MozaicColors.mint,
    pattern: 'stars',
    cardStyle: 'chrome',
    displayFont: 'audiowide',
    bodyFont: 'plusJakarta',
  ),
  ProfileStarterPreset(
    id: 'cyber_os',
    name: 'Y2K OS Window',
    accent: Color(0xFF4CE0FF),
    secondary: Color(0xFF726AFF),
    pattern: 'grid',
    cardStyle: 'window',
    displayFont: 'orbitron',
    bodyFont: 'spaceMono',
  ),
  ProfileStarterPreset(
    id: 'crt_mint',
    name: 'CRT Phosphor',
    accent: Color(0xFF66FFCC),
    secondary: Color(0xFF28E090),
    pattern: 'scanlines',
    cardStyle: 'window',
    displayFont: 'silkscreen',
    bodyFont: 'jetbrains',
  ),
  ProfileStarterPreset(
    id: 'velvet_zine',
    name: 'Dream Zine',
    accent: Color(0xFFE683F5),
    secondary: Color(0xFFFFB4D9),
    pattern: 'aurora',
    cardStyle: 'chrome',
    displayFont: 'playfair',
    bodyFont: 'lora',
  ),
  ProfileStarterPreset(
    id: 'acid_silver',
    name: 'Acid Cyber',
    accent: Color(0xFFC8FF47),
    secondary: Color(0xFF7DE8FF),
    pattern: 'dots',
    cardStyle: 'cyber',
    displayFont: 'syne',
    bodyFont: 'dmSans',
  ),
  ProfileStarterPreset(
    id: 'pearl_pop',
    name: 'Matcha Sticker',
    accent: Color(0xFF7BE8C4),
    secondary: Color(0xFFFFA8D5),
    pattern: 'stars',
    cardStyle: 'sticker',
    displayFont: 'chakra',
    bodyFont: 'plusJakarta',
  ),
];

/// Background overlay patterns for full MySpace profile customization.
class StyleOption {
  const StyleOption(this.id, this.label, this.subtitle);

  final String id;
  final String label;
  final String subtitle;
}

const bgPatternOptions = <StyleOption>[
  StyleOption('stars', 'Orbit Stars', '4-point Y2K stars & rings'),
  StyleOption('grid', 'Wireframe Grid', 'Cyber horizon perspective'),
  StyleOption('aurora', 'Aurora Mesh', 'Soft holographic glow'),
  StyleOption('scanlines', 'CRT Scanlines', 'Retro monitor texture'),
  StyleOption('dots', 'Pixel Matrix', 'Early-2000s dot grid'),
  StyleOption('minimal', 'Clean Wash', 'Pure custom gradient'),
];

const cardStyleOptions = <StyleOption>[
  StyleOption('chrome', 'Frosted Chrome', 'Translucent glass & metallic rim'),
  StyleOption('window', 'Y2K OS Window', 'Retro 2000s titlebar frames'),
  StyleOption('cyber', 'Sharp Cyber', 'Crisp beveled hairline borders'),
  StyleOption('sticker', 'Sticker Pop', 'Bold outline & offset shadow'),
];

const avatarShapeOptions = <StyleOption>[
  StyleOption('starRing', 'Orbit Ring', 'Glowing chrome halo'),
  StyleOption('circle', 'Classic Disc', 'Clean metallic rim'),
  StyleOption('squircle', 'Cyber Squircle', 'Rounded Y2K frame'),
  StyleOption('hex', 'Prism Hex', 'Geometric futuristic cut'),
];

const headerLayoutOptions = <StyleOption>[
  StyleOption('banner', 'Cover Banner', 'Photo header + overlapping avatar'),
  StyleOption('centered', 'Hologram Center', 'Symmetrical MySpace hero'),
  StyleOption('editorial', 'Zine Editorial', 'Left-aligned magazine spread'),
];

/// All block types users can freely add, duplicate, rename, restyle, and drag-reorder.
class BlockTemplate {
  const BlockTemplate({
    required this.type,
    required this.label,
    required this.description,
    required this.defaultTitle,
    required this.icon,
    this.allowMultiple = false,
  });

  final String type;
  final String label;
  final String description;
  final String defaultTitle;
  final IconData icon;
  final bool allowMultiple;
}

const blockTemplates = <BlockTemplate>[
  BlockTemplate(
    type: 'anthem',
    label: 'Profile Anthem',
    description: 'MiniDisc / Spotify player pinned to your page',
    defaultTitle: 'Now Spinning',
    icon: Icons.album_rounded,
  ),
  BlockTemplate(
    type: 'about',
    label: 'About & Status',
    description: 'Your manifesto, bio, and vibe check',
    defaultTitle: 'About Me',
    icon: Icons.person_pin_rounded,
  ),
  BlockTemplate(
    type: 'top_friends',
    label: 'Top Friends',
    description: 'Classic MySpace inner-circle grid',
    defaultTitle: 'Top 4 Orbit',
    icon: Icons.groups_rounded,
  ),
  BlockTemplate(
    type: 'scrapbook',
    label: 'Photo Scrapbook',
    description: 'Visual collage & moodboard gallery',
    defaultTitle: 'Visual Dump',
    icon: Icons.photo_library_rounded,
    allowMultiple: true,
  ),
  BlockTemplate(
    type: 'custom_note',
    label: 'Custom Text Block',
    description: 'Diary note, bucket list, hot takes, anything',
    defaultTitle: 'Midnight Notes',
    icon: Icons.edit_note_rounded,
    allowMultiple: true,
  ),
  BlockTemplate(
    type: 'obsessions',
    label: 'Current Obsessions',
    description: 'Watching / Listening / Reading / Craving',
    defaultTitle: 'Currently Into',
    icon: Icons.bolt_rounded,
    allowMultiple: true,
  ),
  BlockTemplate(
    type: 'links',
    label: 'Links & Socials',
    description: 'Spotify, Letterboxd, SoundCloud, portfolio',
    defaultTitle: 'Find Me Here',
    icon: Icons.link_rounded,
    allowMultiple: true,
  ),
  BlockTemplate(
    type: 'poll',
    label: 'Profile Poll',
    description: 'Interactive question visitors can vote on',
    defaultTitle: 'Vibe Poll',
    icon: Icons.poll_rounded,
    allowMultiple: true,
  ),
  BlockTemplate(
    type: 'mosaic',
    label: 'My Mosaic Tiles',
    description: 'Your 5-trait personality mosaic',
    defaultTitle: 'Personality Mosaic',
    icon: Icons.grid_view_rounded,
  ),
  BlockTemplate(
    type: 'interests',
    label: 'Interests & Tags',
    description: 'Custom tags & hyperfixations',
    defaultTitle: 'Tags',
    icon: Icons.tag_rounded,
  ),
  BlockTemplate(
    type: 'quote',
    label: 'Lyric / Quote Banner',
    description: 'Highlighted quote or favorite lyric',
    defaultTitle: 'Lyric On Repeat',
    icon: Icons.format_quote_rounded,
    allowMultiple: true,
  ),
  BlockTemplate(
    type: 'guestbook',
    label: 'Guestbook Wall',
    description: 'Let visitors sign & leave stickers on your page',
    defaultTitle: 'Sign My Wall',
    icon: Icons.forum_rounded,
  ),
];

BlockTemplate templateForBlockType(String type) {
  return blockTemplates.firstWhere(
    (t) => t.type == type,
    orElse: () => blockTemplates.first,
  );
}

/// Customizable DM chat themes (Instagram DM x Y2K MSN Messenger).
class ChatThemeConfig {
  const ChatThemeConfig({
    required this.id,
    required this.name,
    required this.bubbleGradient,
    required this.glows,
    required this.accent,
  });

  final String id;
  final String name;
  final List<Color> bubbleGradient;
  final List<Color> glows;
  final Color accent;
}

const chatThemes = <ChatThemeConfig>[
  ChatThemeConfig(
    id: 'chrome',
    name: 'Liquid Chrome',
    bubbleGradient: [Color(0xFF726AFF), Color(0xFFB39EF7)],
    glows: [MozaicColors.violet, MozaicColors.orchid, MozaicColors.mint],
    accent: MozaicColors.lavender,
  ),
  ChatThemeConfig(
    id: 'cyber_mint',
    name: 'Cyber Mint',
    bubbleGradient: [Color(0xFF00B89C), Color(0xFF78FFE0)],
    glows: [Color(0xFF00C9A7), Color(0xFF6AE8FF), MozaicColors.violet],
    accent: MozaicColors.mint,
  ),
  ChatThemeConfig(
    id: 'vapor_orchid',
    name: 'Vapor Orchid',
    bubbleGradient: [Color(0xFFC93BF0), Color(0xFFFF88D1)],
    glows: [MozaicColors.orchid, Color(0xFFFF6EB4), MozaicColors.violet],
    accent: MozaicColors.orchid,
  ),
  ChatThemeConfig(
    id: 'ice_prism',
    name: 'Ice Prism',
    bubbleGradient: [Color(0xFF2E8BFF), Color(0xFF7DE8FF)],
    glows: [Color(0xFF3E92FF), Color(0xFF8BE8FF), Color(0xFFB39EF7)],
    accent: MozaicColors.iceCyan,
  ),
  ChatThemeConfig(
    id: 'sunset_y2k',
    name: 'Sunset Disc',
    bubbleGradient: [Color(0xFFFF6B6B), Color(0xFFFFB86C)],
    glows: [Color(0xFFFF6B8B), Color(0xFFFFB86C), MozaicColors.orchid],
    accent: Color(0xFFFFA86C),
  ),
];

ChatThemeConfig chatThemeById(String id) {
  return chatThemes.firstWhere((t) => t.id == id, orElse: () => chatThemes.first);
}
