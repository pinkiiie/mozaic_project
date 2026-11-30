import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import '../data/media_gallery.dart';
import '../data/models.dart';
import '../data/music_catalog.dart';
import '../profile_theme.dart';
import '../services/photo_upload.dart';
import '../theme.dart';
import '../widgets/aurora_background.dart';
import '../widgets/avatar.dart';
import '../widgets/glass_card.dart';
import '../widgets/music_player_card.dart';
import '../widgets/y2k_visuals.dart';

/// Full-freedom MySpace-level Profile Studio:
/// - Upload a custom Profile Picture & Cover Banner from your device
/// - Build a custom Color Palette (1 to 5 colors via HSV Color Picker or #RRGGBB Hex Code)
/// - Choose custom Display & Body Google Fonts
/// - Add a multi-track Spotify-style Profile Playlist or single anthem
/// - Decorate with Polaroid/Filmstrip photo scrapbooks, Y2K stickers, scrolling marquee & drag-reorderable blocks.
class CustomizeScreen extends StatefulWidget {
  const CustomizeScreen({super.key});

  @override
  State<CustomizeScreen> createState() => _CustomizeScreenState();
}

class _CustomizeScreenState extends State<CustomizeScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  late ProfileStyle _style;
  late List<ProfileBlock> _blocks;
  late List<MusicTrack> _playlist;
  late String _avatarMediaId;
  late List<String> _topFriends;

  late TextEditingController _statusCtrl;
  late TextEditingController _marqueeCtrl;
  late TextEditingController _playlistTitleCtrl;

  bool _uploadingAvatar = false;
  bool _uploadingCover = false;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 4, vsync: this);
    final me = store.me!;
    _style = me.style.copy();
    _blocks = me.customBlocks.map((b) => b.copy()).toList();
    _playlist = List<MusicTrack>.of(me.playlist);
    _avatarMediaId = me.avatarMediaId;
    _topFriends = List<String>.of(me.topFriends);

    _statusCtrl = TextEditingController(text: me.statusLine);
    _marqueeCtrl = TextEditingController(text: _style.marqueeText);
    _playlistTitleCtrl = TextEditingController(text: me.playlistTitle);
  }

  @override
  void dispose() {
    _tabs.dispose();
    _statusCtrl.dispose();
    _marqueeCtrl.dispose();
    _playlistTitleCtrl.dispose();
    super.dispose();
  }

  void _save() {
    _style.marqueeText = _marqueeCtrl.text.trim();
    store.saveFullProfileCustomization(
      style: _style,
      blocks: _blocks,
      playlist: _playlist,
      playlistTitle: _playlistTitleCtrl.text.trim(),
      avatarMediaId: _avatarMediaId,
      topFriends: _topFriends,
      statusLine: _statusCtrl.text.trim(),
    );
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile space updated!')),
    );
  }

  String _toHex(int argb) {
    final c = Color(argb);
    final r = (c.r * 255).round().toRadixString(16).padLeft(2, '0');
    final g = (c.g * 255).round().toRadixString(16).padLeft(2, '0');
    final b = (c.b * 255).round().toRadixString(16).padLeft(2, '0');
    return '#${(r + g + b).toUpperCase()}';
  }

  Future<void> _uploadProfilePicture() async {
    setState(() => _uploadingAvatar = true);
    final mediaId = await pickUserPhotoAsMediaId();
    if (!mounted) return;
    setState(() {
      _uploadingAvatar = false;
      if (mediaId != null) _avatarMediaId = mediaId;
    });
  }

  Future<void> _uploadCoverBanner() async {
    setState(() => _uploadingCover = true);
    final mediaId = await pickUserPhotoAsMediaId();
    if (!mounted) return;
    setState(() {
      _uploadingCover = false;
      if (mediaId != null) _style.coverMediaId = mediaId;
    });
  }

  Future<void> _editPaletteColor(int index) async {
    final picked = await showMozaicColorPicker(
      context,
      title: 'Palette Color ${index + 1} of 5',
      initialColor: Color(_style.paletteColors[index]),
    );
    if (picked != null && mounted) {
      setState(() => _style.paletteColors[index] = picked.toARGB32());
    }
  }

  Future<void> _addPaletteColor() async {
    if (_style.paletteColors.length >= 5) return;
    const defaults = [0xFFB39EF7, 0xFF96FEE2, 0xFFD574F1, 0xFF4CE0FF, 0xFFFFB4D9];
    final seed = defaults[_style.paletteColors.length % defaults.length];
    final picked = await showMozaicColorPicker(
      context,
      title: 'Add Color (${_style.paletteColors.length + 1}/5)',
      initialColor: Color(seed),
    );
    if (picked != null && mounted) {
      setState(() => _style.paletteColors.add(picked.toARGB32()));
    }
  }

  Future<void> _pickCustomCanvasColor() async {
    final picked = await showMozaicColorPicker(
      context,
      title: 'Custom Canvas Backdrop',
      initialColor: _style.customBg ?? const Color(0xFF0A0D1C),
      allowClear: true,
    );
    if (picked != null && mounted) {
      setState(() {
        _style.customBgColor = picked.a == 0 ? 0 : picked.toARGB32();
      });
    }
  }

  Future<void> _addTrackToPlaylist() async {
    final track = await showTrackPickerSheet(context);
    if (track != null && mounted) {
      setState(() => _playlist.add(track));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = MozaicPalette.of(context);
    final me = store.me!;
    final accent = _style.accent;
    final readable = MozaicColors.readableAccent(accent, isDark: p.isDark);

    return Scaffold(
      backgroundColor: p.canvas,
      body: AuroraBackground(
        glows: _style.glows,
        pattern: _style.bgPattern,
        customBaseColor: _style.customBg,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Column(
                children: [
                  // Top Studio App Bar
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 14, 8),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: Icon(Icons.close_rounded, color: p.text),
                          tooltip: 'Discard',
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Profile Studio',
                                style: MozaicTheme.display(20, context: context),
                              ),
                              Text(
                                'Colors · Fonts · Music · Decorations',
                                style: ProfileFonts.mono(10.5, color: readable, weight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                        const ThemeModeButton(compact: true),
                        const SizedBox(width: 8),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: accent,
                            foregroundColor: MozaicColors.contrastOn(accent),
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          onPressed: _save,
                          child: const Text('Save', style: TextStyle(fontWeight: FontWeight.w800)),
                        ),
                      ],
                    ),
                  ),

                  // Live Mini Preview Card
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
                    child: _LiveProfilePreview(
                      me: me,
                      style: _style,
                      avatarMediaId: _avatarMediaId,
                      statusLine: _statusCtrl.text,
                      marqueeText: _marqueeCtrl.text,
                      trackCount: _playlist.length,
                    ),
                  ),

                  // 4 Studio Category Tabs
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: p.isDark
                          ? Colors.white.withValues(alpha: 0.06)
                          : Colors.black.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: p.border),
                    ),
                    child: TabBar(
                      controller: _tabs,
                      indicatorSize: TabBarIndicatorSize.tab,
                      dividerColor: Colors.transparent,
                      indicator: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: accent.withValues(alpha: p.isDark ? 0.28 : 0.22),
                        border: Border.all(color: accent.withValues(alpha: 0.6)),
                      ),
                      labelColor: p.text,
                      unselectedLabelColor: p.textMuted,
                      labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                      tabs: const [
                        Tab(text: 'Colors'),
                        Tab(text: 'Fonts'),
                        Tab(text: 'Music'),
                        Tab(text: 'Blocks'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Tab Views
                  Expanded(
                    child: TabBarView(
                      controller: _tabs,
                      children: [
                        _buildPaletteAndPhotosTab(context),
                        _buildFontsAndDecorTab(context),
                        _buildMusicAndFriendsTab(context),
                        _buildBlocksTab(context),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ==================== TAB 1: COLORS, AVATAR & VISUAL STYLE ====================

  Widget _buildPaletteAndPhotosTab(BuildContext context) {
    final p = MozaicPalette.of(context);
    final accent = _style.accent;
    final readable = MozaicColors.readableAccent(accent, isDark: p.isDark);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 36),
      children: [
        // Profile Picture Upload + Quick Picker
        GlassCard(
          cardStyle: _style.cardStyle,
          accentColor: accent,
          windowTitle: 'AVATAR.PNG',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Avatar(
                    name: store.me!.name,
                    typeName: store.me!.typeName,
                    mediaId: _avatarMediaId,
                    size: 62,
                    accentColor: accent,
                    shape: _style.avatarShape,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Profile Picture', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: p.text)),
                        const SizedBox(height: 2),
                        Text(
                          'Upload your own photo or pick a Y2K visual',
                          style: TextStyle(fontSize: 12, color: p.textMuted),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: accent,
                                foregroundColor: MozaicColors.contrastOn(accent),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                minimumSize: Size.zero,
                              ),
                              onPressed: _uploadingAvatar ? null : _uploadProfilePicture,
                              icon: Icon(
                                _uploadingAvatar ? Icons.hourglass_top_rounded : Icons.upload_rounded,
                                size: 16,
                              ),
                              label: Text(
                                _uploadingAvatar ? 'Loading...' : 'Upload Photo',
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                              ),
                            ),
                            if (_avatarMediaId.isNotEmpty)
                              OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: p.textMuted,
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                  minimumSize: Size.zero,
                                ),
                                onPressed: () => setState(() => _avatarMediaId = ''),
                                child: const Text('Use Initial', style: TextStyle(fontSize: 12)),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 54,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: galleryMediaItems.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final item = galleryMediaItems[i];
                    final selected = _avatarMediaId == item.id;
                    return GestureDetector(
                      onTap: () => setState(() => _avatarMediaId = item.id),
                      child: Container(
                        width: 54,
                        height: 54,
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected ? accent : p.border,
                            width: selected ? 2.2 : 1,
                          ),
                        ),
                        child: Y2kVisualFrame(mediaId: item.id, borderRadius: 10),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Custom Color Palette Builder (Max 5 User Colors via HSV or Hex!)
        GlassCard(
          cardStyle: _style.cardStyle,
          accentColor: accent,
          windowTitle: 'PALETTE.HEX (${_style.paletteColors.length}/5)',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your Custom Color Palette',
                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: p.text),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Pick up to 5 colors using the color wheel or #HEX code. Tap any swatch to edit.',
                          style: TextStyle(fontSize: 12, color: p.textMuted),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${_style.paletteColors.length}/5',
                    style: ProfileFonts.mono(13, color: readable, weight: FontWeight.w800),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Swatches grid
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (var i = 0; i < _style.paletteColors.length; i++)
                    GestureDetector(
                      onTap: () => _editPaletteColor(i),
                      child: Container(
                        width: 96,
                        padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          color: p.isDark
                              ? Colors.white.withValues(alpha: 0.06)
                              : Colors.black.withValues(alpha: 0.04),
                          border: Border.all(color: Color(_style.paletteColors[i]).withValues(alpha: 0.8), width: 1.4),
                        ),
                        child: Column(
                          children: [
                            Stack(
                              children: [
                                Container(
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: Color(_style.paletteColors[i]),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: Colors.white.withValues(alpha: 0.4)),
                                  ),
                                ),
                                if (_style.paletteColors.length > 1)
                                  Positioned(
                                    top: 3,
                                    right: 3,
                                    child: GestureDetector(
                                      onTap: () => setState(() => _style.paletteColors.removeAt(i)),
                                      child: Container(
                                        width: 20,
                                        height: 20,
                                        decoration: BoxDecoration(
                                          color: Colors.black.withValues(alpha: 0.62),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(Icons.close_rounded, size: 13, color: Colors.white),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _toHex(_style.paletteColors[i]),
                              style: ProfileFonts.mono(10.5, color: p.text, weight: FontWeight.w700),
                            ),
                            Text(
                              i == 0 ? 'Primary' : (i == 1 ? 'Secondary' : 'Accent ${i + 1}'),
                              style: TextStyle(fontSize: 10, color: p.textMuted),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (_style.paletteColors.length < 5)
                    GestureDetector(
                      onTap: _addPaletteColor,
                      child: Container(
                        width: 96,
                        height: 92,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: p.borderStrong, width: 1.4),
                          color: p.isDark
                              ? Colors.white.withValues(alpha: 0.04)
                              : Colors.black.withValues(alpha: 0.03),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_circle_outline_rounded, color: readable, size: 24),
                            const SizedBox(height: 4),
                            Text(
                              'Add Color',
                              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: p.text),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              // Custom canvas backdrop override
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: p.text,
                        side: BorderSide(color: p.borderStrong),
                        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: _pickCustomCanvasColor,
                      icon: Container(
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _style.customBg ?? p.canvas,
                          border: Border.all(color: p.borderStrong),
                        ),
                      ),
                      label: Text(
                        _style.customBg == null
                            ? 'Page Background: Theme Auto'
                            : 'Page Background: ${_toHex(_style.customBgColor)}',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text('Quick Starter Palettes (optional)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: p.textMuted)),
              const SizedBox(height: 8),
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: profileStarterPresets.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final preset = profileStarterPresets[i];
                    return ActionChip(
                      avatar: Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(colors: [preset.accent, preset.secondary]),
                        ),
                      ),
                      label: Text(preset.name, style: TextStyle(fontSize: 12, color: p.text)),
                      backgroundColor: p.isDark
                          ? Colors.white.withValues(alpha: 0.06)
                          : Colors.black.withValues(alpha: 0.04),
                      side: BorderSide(color: p.border),
                      onPressed: () => setState(() {
                        _style.paletteColors = [
                          preset.accent.toARGB32(),
                          preset.secondary.toARGB32(),
                          Color.lerp(preset.accent, preset.secondary, 0.5)!.toARGB32(),
                        ];
                        _style.bgPattern = preset.pattern;
                        _style.cardStyle = preset.cardStyle;
                        _style.displayFont = preset.displayFont;
                        _style.bodyFont = preset.bodyFont;
                      }),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Cover Banner Upload + Picker
        GlassCard(
          cardStyle: _style.cardStyle,
          accentColor: accent,
          windowTitle: 'COVER_BANNER.JPG',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('Cover Banner', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: p.text)),
                  ),
                  TextButton.icon(
                    onPressed: _uploadingCover ? null : _uploadCoverBanner,
                    icon: Icon(_uploadingCover ? Icons.hourglass_top_rounded : Icons.upload_rounded, size: 16),
                    label: Text(_uploadingCover ? 'Loading...' : 'Upload Banner'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 68,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    GestureDetector(
                      onTap: () => setState(() => _style.coverMediaId = ''),
                      child: Container(
                        width: 84,
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _style.coverMediaId.isEmpty ? accent : p.border,
                            width: _style.coverMediaId.isEmpty ? 2 : 1,
                          ),
                          color: p.isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.04),
                        ),
                        child: Center(
                          child: Text('None', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: p.textMuted)),
                        ),
                      ),
                    ),
                    for (final item in galleryMediaItems)
                      GestureDetector(
                        onTap: () => setState(() => _style.coverMediaId = item.id),
                        child: Container(
                          width: 102,
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _style.coverMediaId == item.id ? accent : p.border,
                              width: _style.coverMediaId == item.id ? 2.2 : 1,
                            ),
                          ),
                          child: Y2kVisualFrame(mediaId: item.id, borderRadius: 9),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Pattern, Card Style, Radius & Opacity
        GlassCard(
          cardStyle: _style.cardStyle,
          accentColor: accent,
          windowTitle: 'SURFACE_ENGINE',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Backdrop Pattern', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: p.text)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final opt in bgPatternOptions)
                    _OptionTile(
                      label: opt.label,
                      selected: _style.bgPattern == opt.id,
                      accent: accent,
                      onTap: () => setState(() => _style.bgPattern = opt.id),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Text('Card Frame Style', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: p.text)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final opt in cardStyleOptions)
                    _OptionTile(
                      label: opt.label,
                      selected: _style.cardStyle == opt.id,
                      accent: accent,
                      onTap: () => setState(() => _style.cardStyle = opt.id),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Text('Corner Radius', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: p.text)),
                  const Spacer(),
                  Text('${_style.cornerRadius.round()} px', style: ProfileFonts.mono(12, color: readable)),
                ],
              ),
              Slider(
                value: _style.cornerRadius.clamp(4, 30),
                min: 4,
                max: 30,
                activeColor: readable,
                onChanged: (v) => setState(() => _style.cornerRadius = v),
              ),
              Row(
                children: [
                  Text('Glass Intensity', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: p.text)),
                  const Spacer(),
                  Text('${(_style.cardOpacity * 100).round()}%', style: ProfileFonts.mono(12, color: readable)),
                ],
              ),
              Slider(
                value: _style.cardOpacity.clamp(0.06, 0.30),
                min: 0.06,
                max: 0.30,
                activeColor: readable,
                onChanged: (v) => setState(() => _style.cardOpacity = v),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ==================== TAB 2: FONTS, STICKERS & MARQUEE ====================

  Widget _buildFontsAndDecorTab(BuildContext context) {
    final p = MozaicPalette.of(context);
    final accent = _style.accent;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 36),
      children: [
        // Display Font Picker (rendered in each actual Google Font!)
        GlassCard(
          cardStyle: _style.cardStyle,
          accentColor: accent,
          windowTitle: 'DISPLAY_FONT.TTF',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Display / Heading Font', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: p.text)),
              const SizedBox(height: 10),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 2.45,
                ),
                itemCount: ProfileFonts.displayChoices.length,
                itemBuilder: (_, i) {
                  final f = ProfileFonts.displayChoices[i];
                  final selected = _style.displayFont == f.id;
                  return GestureDetector(
                    onTap: () => setState(() => _style.displayFont = f.id),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        color: selected
                            ? accent.withValues(alpha: p.isDark ? 0.24 : 0.16)
                            : (p.isDark
                                ? Colors.white.withValues(alpha: 0.05)
                                : Colors.black.withValues(alpha: 0.03)),
                        border: Border.all(
                          color: selected ? accent : p.border,
                          width: selected ? 1.8 : 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            f.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: ProfileFonts.display(f.id, 15, color: p.text),
                          ),
                          Text(
                            f.vibe,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 10.5, color: p.textMuted),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Body Font Picker
        GlassCard(
          cardStyle: _style.cardStyle,
          accentColor: accent,
          windowTitle: 'BODY_FONT.TTF',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Body & Bio Font', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: p.text)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final f in ProfileFonts.bodyChoices)
                    GestureDetector(
                      onTap: () => setState(() => _style.bodyFont = f.id),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: _style.bodyFont == f.id
                              ? accent.withValues(alpha: p.isDark ? 0.24 : 0.16)
                              : (p.isDark
                                  ? Colors.white.withValues(alpha: 0.05)
                                  : Colors.black.withValues(alpha: 0.03)),
                          border: Border.all(
                            color: _style.bodyFont == f.id ? accent : p.border,
                            width: _style.bodyFont == f.id ? 1.6 : 1,
                          ),
                        ),
                        child: Text(
                          '${f.label} (${f.vibe})',
                          style: ProfileFonts.body(f.id, 13, color: p.text),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Header Layout & Avatar Frame
        GlassCard(
          cardStyle: _style.cardStyle,
          accentColor: accent,
          windowTitle: 'LAYOUT_FRAME',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Header Layout', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: p.text)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final opt in headerLayoutOptions)
                    _OptionTile(
                      label: opt.label,
                      selected: _style.headerLayout == opt.id,
                      accent: accent,
                      onTap: () => setState(() => _style.headerLayout = opt.id),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Text('Avatar Frame Shape', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: p.text)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final opt in avatarShapeOptions)
                    _OptionTile(
                      label: opt.label,
                      selected: _style.avatarShape == opt.id,
                      accent: accent,
                      onTap: () => setState(() => _style.avatarShape = opt.id),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Decorations: Pinned Y2K Stickers + Scrolling Marquee + Live Status
        GlassCard(
          cardStyle: _style.cardStyle,
          accentColor: accent,
          windowTitle: 'DECORATIONS.Y2K',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Pin Y2K Stickers to Your Profile', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: p.text)),
              const SizedBox(height: 4),
              Text('Tap stickers to pin or unpin them on your header.', style: TextStyle(fontSize: 12, color: p.textMuted)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final st in y2kStickers)
                    GestureDetector(
                      onTap: () => setState(() {
                        if (!_style.pinnedStickers.remove(st.id)) {
                          if (_style.pinnedStickers.length < 4) {
                            _style.pinnedStickers.add(st.id);
                          }
                        }
                      }),
                      child: Opacity(
                        opacity: _style.pinnedStickers.contains(st.id) ? 1.0 : 0.45,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Y2kStickerBadge(stickerId: st.id, compact: true),
                            if (_style.pinnedStickers.contains(st.id))
                              Positioned(
                                top: -5,
                                right: -5,
                                child: Container(
                                  width: 18,
                                  height: 18,
                                  decoration: BoxDecoration(
                                    color: accent,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: p.canvas, width: 1.5),
                                  ),
                                  child: Icon(
                                    Icons.check_rounded,
                                    size: 12,
                                    color: MozaicColors.contrastOn(accent),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _marqueeCtrl,
                onChanged: (_) => setState(() {}),
                decoration: mozaicField(
                  context,
                  'Scrolling Y2K Marquee Ticker (optional)',
                  hint: '✦ WELCOME TO MY SPACE ✦ SIGN MY GUESTBOOK ✦',
                  prefixIcon: const Icon(Icons.auto_awesome_rounded, size: 18),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _statusCtrl,
                onChanged: (_) => setState(() {}),
                decoration: mozaicField(
                  context,
                  'Live Status Line',
                  hint: 'e.g. burning a fresh mixtape for Friday night',
                  prefixIcon: const Icon(Icons.bolt_rounded, size: 18),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ==================== TAB 3: MUSIC PLAYLIST & TOP FRIENDS ====================

  Widget _buildMusicAndFriendsTab(BuildContext context) {
    final p = MozaicPalette.of(context);
    final accent = _style.accent;
    final readable = MozaicColors.readableAccent(accent, isDark: p.isDark);
    final people = store.others;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 36),
      children: [
        GlassCard(
          cardStyle: _style.cardStyle,
          accentColor: accent,
          windowTitle: 'PLAYLIST.M3U',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('Profile Music & Playlist', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: p.text)),
                  ),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: accent,
                      foregroundColor: MozaicColors.contrastOn(accent),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      minimumSize: Size.zero,
                    ),
                    onPressed: _addTrackToPlaylist,
                    icon: const Icon(Icons.add_rounded, size: 17),
                    label: const Text('Add Track', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Add 1 anthem or build a multi-track Spotify playlist directly on your page.',
                style: TextStyle(fontSize: 12, color: p.textMuted),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _playlistTitleCtrl,
                decoration: mozaicField(
                  context,
                  'Playlist / Deck Title',
                  hint: 'e.g. 3AM Chrome Rotation',
                  prefixIcon: const Icon(Icons.queue_music_rounded, size: 18),
                ),
              ),
              const SizedBox(height: 12),
              if (_playlist.isEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: p.border),
                  ),
                  child: Center(
                    child: Text(
                      'No tracks yet — tap "Add Track" to pick from the catalog or paste a Spotify URL.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: p.textMuted, fontSize: 13),
                    ),
                  ),
                )
              else
                Column(
                  children: [
                    for (var i = 0; i < _playlist.length; i++)
                      Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          color: p.isDark
                              ? Colors.white.withValues(alpha: 0.06)
                              : Colors.black.withValues(alpha: 0.03),
                          border: Border.all(color: i == 0 ? accent.withValues(alpha: 0.6) : p.border),
                        ),
                        child: Row(
                          children: [
                            Text(
                              '0${i + 1}',
                              style: ProfileFonts.mono(12, color: i == 0 ? readable : p.textSubtle, weight: FontWeight.w800),
                            ),
                            const SizedBox(width: 10),
                            Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: SweepGradient(
                                  colors: [_playlist[i].color, Colors.white, _playlist[i].accent, _playlist[i].color],
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _playlist[i].title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: p.text),
                                  ),
                                  Text(
                                    '${_playlist[i].artist} · ${_playlist[i].durationLabel}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: 11.5, color: p.textMuted),
                                  ),
                                ],
                              ),
                            ),
                            if (i > 0)
                              IconButton(
                                iconSize: 18,
                                visualDensity: VisualDensity.compact,
                                onPressed: () => setState(() {
                                  final t = _playlist.removeAt(i);
                                  _playlist.insert(i - 1, t);
                                }),
                                icon: Icon(Icons.arrow_upward_rounded, color: p.textMuted),
                              ),
                            IconButton(
                              iconSize: 18,
                              visualDensity: VisualDensity.compact,
                              onPressed: () => setState(() => _playlist.removeAt(i)),
                              icon: Icon(Icons.delete_outline_rounded, color: p.textMuted),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Top Friends Selector (MySpace Orbit)
        GlassCard(
          cardStyle: _style.cardStyle,
          accentColor: accent,
          windowTitle: 'TOP_ORBIT (${_topFriends.length}/6)',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Top Friends Orbit', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: p.text)),
              const SizedBox(height: 4),
              Text('Pin up to 6 favorite people to your profile front page.', style: TextStyle(fontSize: 12, color: p.textMuted)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final person in people)
                    FilterChip(
                      selected: _topFriends.contains(person.id),
                      avatar: Avatar(
                        name: person.name,
                        typeName: person.typeName,
                        mediaId: person.avatarMediaId,
                        size: 24,
                        accentColor: person.style.accent,
                      ),
                      label: Text(person.name, style: TextStyle(fontSize: 12.5, color: p.text)),
                      selectedColor: accent.withValues(alpha: p.isDark ? 0.28 : 0.20),
                      backgroundColor: p.isDark
                          ? Colors.white.withValues(alpha: 0.05)
                          : Colors.black.withValues(alpha: 0.03),
                      side: BorderSide(
                        color: _topFriends.contains(person.id) ? accent : p.border,
                      ),
                      onSelected: (sel) => setState(() {
                        if (sel) {
                          if (_topFriends.length < 6) _topFriends.add(person.id);
                        } else {
                          _topFriends.remove(person.id);
                        }
                      }),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ==================== TAB 4: DRAG-AND-DROP BLOCKS & SCRAPBOOKS ====================

  Widget _buildBlocksTab(BuildContext context) {
    final p = MozaicPalette.of(context);
    final accent = _style.accent;
    final readable = MozaicColors.readableAccent(accent, isDark: p.isDark);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Drag to move blocks · Tap edit to decorate & add photos',
                  style: TextStyle(fontSize: 12, color: p.textMuted),
                ),
              ),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: MozaicColors.contrastOn(accent),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  minimumSize: Size.zero,
                ),
                onPressed: _showAddBlockSheet,
                icon: const Icon(Icons.add_rounded, size: 17),
                label: const Text('Add Block', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
              ),
            ],
          ),
        ),
        Expanded(
          child: ReorderableListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 36),
            itemCount: _blocks.length,
            // ignore: deprecated_member_use
            onReorder: (oldIndex, newIndex) {
              setState(() {
                if (newIndex > oldIndex) newIndex -= 1;
                final item = _blocks.removeAt(oldIndex);
                _blocks.insert(newIndex, item);
              });
            },
            itemBuilder: (_, i) {
              final block = _blocks[i];
              final tpl = templateForBlockType(block.type);
              final blockAccent = block.accent ?? accent;

              return Container(
                key: ValueKey(block.id),
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: p.isDark
                      ? Colors.white.withValues(alpha: block.visible ? 0.08 : 0.03)
                      : Colors.white.withValues(alpha: block.visible ? 0.90 : 0.45),
                  border: Border.all(
                    color: block.visible ? blockAccent.withValues(alpha: 0.45) : p.border,
                    width: 1.1,
                  ),
                ),
                child: Row(
                  children: [
                    ReorderableDragStartListener(
                      index: i,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: Icon(Icons.drag_indicator_rounded, color: p.textMuted),
                      ),
                    ),
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: blockAccent.withValues(alpha: p.isDark ? 0.22 : 0.16),
                      ),
                      child: Icon(tpl.icon, size: 18, color: MozaicColors.readableAccent(blockAccent, isDark: p.isDark)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            block.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              color: block.visible ? p.text : p.textMuted,
                            ),
                          ),
                          Text(
                            tpl.label,
                            style: TextStyle(fontSize: 11.5, color: p.textMuted),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      iconSize: 20,
                      tooltip: 'Edit block content & photos',
                      onPressed: () => _editBlockModal(block),
                      icon: Icon(Icons.tune_rounded, color: readable),
                    ),
                    IconButton(
                      iconSize: 20,
                      tooltip: block.visible ? 'Hide block' : 'Show block',
                      onPressed: () => setState(() => block.visible = !block.visible),
                      icon: Icon(
                        block.visible ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                        color: p.textMuted,
                      ),
                    ),
                    IconButton(
                      iconSize: 20,
                      tooltip: 'Delete block',
                      onPressed: () => setState(() => _blocks.removeAt(i)),
                      icon: Icon(Icons.delete_outline_rounded, color: p.textMuted),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _showAddBlockSheet() async {
    final p = MozaicPalette.of(context);
    final chosen = await showModalBottomSheet<BlockTemplate>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        height: MediaQuery.of(context).size.height * 0.72,
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        decoration: BoxDecoration(
          color: p.surfaceElevated,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border(top: BorderSide(color: p.borderStrong, width: 1.4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: p.borderStrong, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 14),
            Text('Add Profile Block', style: MozaicTheme.display(20, context: context)),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.separated(
                itemCount: blockTemplates.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (_, i) {
                  final tpl = blockTemplates[i];
                  return ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: p.border),
                    ),
                    tileColor: p.isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.03),
                    leading: Icon(tpl.icon, color: _style.accent),
                    title: Text(tpl.label, style: TextStyle(fontWeight: FontWeight.w800, color: p.text)),
                    subtitle: Text(tpl.description, style: TextStyle(fontSize: 12, color: p.textMuted)),
                    trailing: Icon(Icons.add_circle_outline_rounded, color: p.textMuted),
                    onTap: () => Navigator.of(context).pop(tpl),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );

    if (chosen == null || !mounted) return;
    final newBlock = ProfileBlock(
      id: 'blk_${DateTime.now().microsecondsSinceEpoch}',
      type: chosen.type,
      title: chosen.defaultTitle,
      data: _defaultDataForType(chosen.type),
    );
    setState(() => _blocks.add(newBlock));
    await _editBlockModal(newBlock);
  }

  Map<String, dynamic> _defaultDataForType(String type) {
    switch (type) {
      case 'scrapbook':
        return {
          'layout': 'polaroid',
          'mediaIds': ['photo_minidisc', 'photo_digicam_matcha'],
          'caption': 'my visual moodboard',
        };
      case 'custom_note':
        return {'text': 'Write a diary entry, hot take, or manifesto here.'};
      case 'quote':
        return {'quote': 'Stay glossy, stay curious.'};
      case 'obsessions':
        return {
          'items': [
            {'label': 'Listening', 'value': 'Daft Punk — Discovery'},
            {'label': 'Watching', 'value': 'Late 90s sci-fi anime'},
          ],
        };
      case 'links':
        return {
          'links': [
            {'label': 'Spotify', 'url': 'open.spotify.com'},
            {'label': 'Letterboxd', 'url': 'letterboxd.com'},
          ],
        };
      case 'poll':
        return {
          'question': 'Pick the vibe:',
          'options': ['Option A', 'Option B'],
          'votes': <String, int>{},
        };
      default:
        return {};
    }
  }

  Future<void> _editBlockModal(ProfileBlock block) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _BlockEditorSheet(
        block: block,
        paletteColors: _style.paletteColors,
        onChanged: () => setState(() {}),
      ),
    );
  }
}

/// Live updating miniature preview of the user's MySpace-style profile header & palette.
class _LiveProfilePreview extends StatelessWidget {
  const _LiveProfilePreview({
    required this.me,
    required this.style,
    required this.avatarMediaId,
    required this.statusLine,
    required this.marqueeText,
    required this.trackCount,
  });

  final Profile me;
  final ProfileStyle style;
  final String avatarMediaId;
  final String statusLine;
  final String marqueeText;
  final int trackCount;

  @override
  Widget build(BuildContext context) {
    final p = MozaicPalette.of(context);
    final accent = style.accent;
    final readable = MozaicColors.readableAccent(accent, isDark: p.isDark);

    return GlassCard(
      cardStyle: style.cardStyle,
      accentColor: accent,
      radius: style.cornerRadius.clamp(8, 26),
      opacityOverride: style.cardOpacity,
      windowTitle: '${me.username.toUpperCase()} // LIVE PREVIEW',
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (style.coverMediaId.isNotEmpty)
            SizedBox(
              height: 58,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Y2kVisualFrame(
                    mediaId: style.coverMediaId,
                    borderRadius: 0,
                    height: 58,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, p.canvas.withValues(alpha: 0.72)],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Row(
              children: [
                Avatar(
                  name: me.name,
                  typeName: me.typeName,
                  mediaId: avatarMediaId,
                  size: 46,
                  accentColor: accent,
                  shape: style.avatarShape,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        me.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: ProfileFonts.display(style.displayFont, 18, color: p.text),
                      ),
                      Text(
                        statusLine.trim().isNotEmpty ? statusLine.trim() : '@${me.username}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: ProfileFonts.body(style.bodyFont, 12, color: p.textMuted),
                      ),
                    ],
                  ),
                ),
                // Live 5-color palette dots
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final c in style.palette)
                          Container(
                            width: 12,
                            height: 12,
                            margin: const EdgeInsets.only(left: 3),
                            decoration: BoxDecoration(
                              color: c,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white.withValues(alpha: 0.6), width: 1),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '♪ $trackCount ${trackCount == 1 ? 'track' : 'tracks'}',
                      style: ProfileFonts.mono(10, color: readable, weight: FontWeight.w700),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (marqueeText.trim().isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
              child: Y2kMarqueeStrip(
                text: marqueeText,
                accent: accent,
                secondary: style.secondary,
              ),
            ),
        ],
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = MozaicPalette.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: selected
              ? accent.withValues(alpha: p.isDark ? 0.25 : 0.18)
              : (p.isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.03)),
          border: Border.all(color: selected ? accent : p.border, width: selected ? 1.6 : 1),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            color: p.text,
          ),
        ),
      ),
    );
  }
}

/// Rich modal editor for any ProfileBlock (title, accent color, Scrapbook photo uploads & layout,
/// Custom notes, Obsessions, Links, Polls, Quotes).
class _BlockEditorSheet extends StatefulWidget {
  const _BlockEditorSheet({
    required this.block,
    required this.paletteColors,
    required this.onChanged,
  });

  final ProfileBlock block;
  final List<int> paletteColors;
  final VoidCallback onChanged;

  @override
  State<_BlockEditorSheet> createState() => _BlockEditorSheetState();
}

class _BlockEditorSheetState extends State<_BlockEditorSheet> {
  late TextEditingController _titleCtrl;
  late TextEditingController _bodyCtrl;
  late TextEditingController _captionCtrl;
  late TextEditingController _pollQCtrl;
  late TextEditingController _pollOptCtrl;
  late TextEditingController _obsLabelCtrl;
  late TextEditingController _obsValCtrl;
  late TextEditingController _linkLabelCtrl;
  late TextEditingController _linkUrlCtrl;
  bool _uploading = false;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.block.title);
    _bodyCtrl = TextEditingController(
      text: widget.block.type == 'quote'
          ? (widget.block.data['quote'] as String?) ?? ''
          : (widget.block.data['text'] as String?) ?? '',
    );
    _captionCtrl = TextEditingController(text: (widget.block.data['caption'] as String?) ?? '');
    _pollQCtrl = TextEditingController(text: (widget.block.data['question'] as String?) ?? '');
    _pollOptCtrl = TextEditingController();
    _obsLabelCtrl = TextEditingController();
    _obsValCtrl = TextEditingController();
    _linkLabelCtrl = TextEditingController();
    _linkUrlCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    _captionCtrl.dispose();
    _pollQCtrl.dispose();
    _pollOptCtrl.dispose();
    _obsLabelCtrl.dispose();
    _obsValCtrl.dispose();
    _linkLabelCtrl.dispose();
    _linkUrlCtrl.dispose();
    super.dispose();
  }

  void _commit() {
    widget.block.title = _titleCtrl.text.trim().isEmpty ? widget.block.title : _titleCtrl.text.trim();
    if (widget.block.type == 'custom_note') {
      widget.block.data['text'] = _bodyCtrl.text;
    } else if (widget.block.type == 'quote') {
      widget.block.data['quote'] = _bodyCtrl.text;
    } else if (widget.block.type == 'scrapbook') {
      widget.block.data['caption'] = _captionCtrl.text;
    } else if (widget.block.type == 'poll') {
      widget.block.data['question'] = _pollQCtrl.text;
    }
    widget.onChanged();
  }

  Future<void> _uploadScrapbookPhoto() async {
    setState(() => _uploading = true);
    final mediaId = await pickUserPhotoAsMediaId();
    if (!mounted) return;
    setState(() {
      _uploading = false;
      if (mediaId != null) {
        final list = ((widget.block.data['mediaIds'] as List?) ?? []).map((e) => e.toString()).toList();
        list.add(mediaId);
        widget.block.data['mediaIds'] = list;
        widget.onChanged();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = MozaicPalette.of(context);
    final block = widget.block;

    return Container(
      height: MediaQuery.of(context).size.height * 0.80,
      padding: EdgeInsets.fromLTRB(20, 14, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      decoration: BoxDecoration(
        color: p.surfaceElevated,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(top: BorderSide(color: p.borderStrong, width: 1.4)),
      ),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(color: p.borderStrong, borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Edit ${templateForBlockType(block.type).label}',
                  style: MozaicTheme.display(18, context: context),
                ),
              ),
              FilledButton(
                onPressed: () {
                  _commit();
                  Navigator.of(context).pop();
                },
                child: const Text('Done'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView(
              children: [
                TextField(
                  controller: _titleCtrl,
                  onChanged: (_) => _commit(),
                  decoration: mozaicField(context, 'Block Title'),
                ),
                const SizedBox(height: 14),
                Text('Block Accent Color', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: p.text)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    GestureDetector(
                      onTap: () {
                        setState(() => block.accentOverride = 0);
                        widget.onChanged();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: block.accentOverride == 0 ? p.accent : p.border,
                            width: block.accentOverride == 0 ? 1.8 : 1,
                          ),
                        ),
                        child: Text('Auto', style: TextStyle(fontSize: 12, color: p.text)),
                      ),
                    ),
                    for (final c in widget.paletteColors)
                      GestureDetector(
                        onTap: () {
                          setState(() => block.accentOverride = c);
                          widget.onChanged();
                        },
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: Color(c),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: block.accentOverride == c ? Colors.white : Colors.transparent,
                              width: 2.5,
                            ),
                          ),
                        ),
                      ),
                    GestureDetector(
                      onTap: () async {
                        final picked = await showMozaicColorPicker(
                          context,
                          title: 'Block Color',
                          initialColor: block.accent ?? Color(widget.paletteColors.first),
                        );
                        if (picked != null && mounted) {
                          setState(() => block.accentOverride = picked.toARGB32());
                          widget.onChanged();
                        }
                      },
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: p.borderStrong),
                        ),
                        child: Icon(Icons.colorize_rounded, size: 16, color: p.text),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Type-specific editors
                if (block.type == 'custom_note' || block.type == 'quote') ...[
                  TextField(
                    controller: _bodyCtrl,
                    maxLines: 5,
                    onChanged: (_) => _commit(),
                    decoration: mozaicField(
                      context,
                      block.type == 'quote' ? 'Favorite Lyric or Quote' : 'Text Content',
                    ),
                  ),
                ],

                if (block.type == 'scrapbook') ..._buildScrapbookEditor(context, block),
                if (block.type == 'obsessions') ..._buildObsessionsEditor(context, block),
                if (block.type == 'links') ..._buildLinksEditor(context, block),
                if (block.type == 'poll') ..._buildPollEditor(context, block),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildScrapbookEditor(BuildContext context, ProfileBlock block) {
    final p = MozaicPalette.of(context);
    final mediaIds = ((block.data['mediaIds'] as List?) ?? []).map((e) => e.toString()).toList();
    final layout = (block.data['layout'] as String?) ?? 'polaroid';

    return [
      Text('Decoration Layout', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: p.text)),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final opt in const [
            ('polaroid', 'Polaroid Tape'),
            ('filmstrip', '35mm Film Strip'),
            ('grid', '2-Col Grid'),
            ('hero', 'Full Hero'),
          ])
            _OptionTile(
              label: opt.$2,
              selected: layout == opt.$1,
              accent: p.accent,
              onTap: () {
                setState(() => block.data['layout'] = opt.$1);
                widget.onChanged();
              },
            ),
        ],
      ),
      const SizedBox(height: 14),
      Row(
        children: [
          Expanded(
            child: Text('Photos (${mediaIds.length})', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: p.text)),
          ),
          FilledButton.icon(
            onPressed: _uploading ? null : _uploadScrapbookPhoto,
            icon: Icon(_uploading ? Icons.hourglass_top_rounded : Icons.add_photo_alternate_rounded, size: 17),
            label: Text(_uploading ? 'Uploading...' : 'Upload Photo'),
          ),
        ],
      ),
      const SizedBox(height: 10),
      if (mediaIds.isNotEmpty)
        SizedBox(
          height: 86,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: mediaIds.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) => Stack(
              children: [
                SizedBox(
                  width: 86,
                  height: 86,
                  child: Y2kVisualFrame(mediaId: mediaIds[i], borderRadius: 12),
                ),
                Positioned(
                  top: 4,
                  right: 4,
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        mediaIds.removeAt(i);
                        block.data['mediaIds'] = mediaIds;
                      });
                      widget.onChanged();
                    },
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: const BoxDecoration(color: Colors.black87, shape: BoxShape.circle),
                      child: const Icon(Icons.close_rounded, size: 14, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      const SizedBox(height: 12),
      Text('Or tap Y2K visuals to add:', style: TextStyle(fontSize: 12, color: p.textMuted)),
      const SizedBox(height: 8),
      SizedBox(
        height: 62,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: galleryMediaItems.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (_, i) {
            final item = galleryMediaItems[i];
            return GestureDetector(
              onTap: () {
                setState(() {
                  mediaIds.add(item.id);
                  block.data['mediaIds'] = mediaIds;
                });
                widget.onChanged();
              },
              child: SizedBox(
                width: 62,
                height: 62,
                child: Y2kVisualFrame(mediaId: item.id, borderRadius: 10),
              ),
            );
          },
        ),
      ),
      const SizedBox(height: 14),
      TextField(
        controller: _captionCtrl,
        onChanged: (_) => _commit(),
        decoration: mozaicField(context, 'Scrapbook Caption', hint: 'e.g. shot on 35mm + digicam'),
      ),
    ];
  }

  List<Widget> _buildObsessionsEditor(BuildContext context, ProfileBlock block) {
    final p = MozaicPalette.of(context);
    final items = ((block.data['items'] as List?) ?? [])
        .map((e) => Map<String, String>.from((e as Map).map((k, v) => MapEntry(k.toString(), v.toString()))))
        .toList();

    return [
      for (var i = 0; i < items.length; i++)
        ListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          title: Text('${items[i]['label']}: ${items[i]['value']}', style: TextStyle(color: p.text)),
          trailing: IconButton(
            icon: Icon(Icons.close_rounded, size: 18, color: p.textMuted),
            onPressed: () {
              setState(() {
                items.removeAt(i);
                block.data['items'] = items;
              });
              widget.onChanged();
            },
          ),
        ),
      Row(
        children: [
          Expanded(
            flex: 2,
            child: TextField(
              controller: _obsLabelCtrl,
              decoration: mozaicField(context, 'Category', hint: 'Watching'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: TextField(
              controller: _obsValCtrl,
              decoration: mozaicField(context, 'What you love'),
            ),
          ),
          IconButton(
            onPressed: () {
              if (_obsLabelCtrl.text.trim().isEmpty || _obsValCtrl.text.trim().isEmpty) return;
              setState(() {
                items.add({'label': _obsLabelCtrl.text.trim(), 'value': _obsValCtrl.text.trim()});
                block.data['items'] = items;
                _obsLabelCtrl.clear();
                _obsValCtrl.clear();
              });
              widget.onChanged();
            },
            icon: Icon(Icons.add_circle_rounded, color: p.accent),
          ),
        ],
      ),
    ];
  }

  List<Widget> _buildLinksEditor(BuildContext context, ProfileBlock block) {
    final p = MozaicPalette.of(context);
    final links = ((block.data['links'] as List?) ?? [])
        .map((e) => Map<String, String>.from((e as Map).map((k, v) => MapEntry(k.toString(), v.toString()))))
        .toList();

    return [
      for (var i = 0; i < links.length; i++)
        ListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          title: Text(links[i]['label'] ?? '', style: TextStyle(color: p.text, fontWeight: FontWeight.w700)),
          subtitle: Text(links[i]['url'] ?? '', style: TextStyle(color: p.textMuted, fontSize: 12)),
          trailing: IconButton(
            icon: Icon(Icons.close_rounded, size: 18, color: p.textMuted),
            onPressed: () {
              setState(() {
                links.removeAt(i);
                block.data['links'] = links;
              });
              widget.onChanged();
            },
          ),
        ),
      Row(
        children: [
          Expanded(
            flex: 2,
            child: TextField(
              controller: _linkLabelCtrl,
              decoration: mozaicField(context, 'Label', hint: 'Spotify'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: TextField(
              controller: _linkUrlCtrl,
              decoration: mozaicField(context, 'URL / Handle'),
            ),
          ),
          IconButton(
            onPressed: () {
              if (_linkLabelCtrl.text.trim().isEmpty || _linkUrlCtrl.text.trim().isEmpty) return;
              setState(() {
                links.add({'label': _linkLabelCtrl.text.trim(), 'url': _linkUrlCtrl.text.trim()});
                block.data['links'] = links;
                _linkLabelCtrl.clear();
                _linkUrlCtrl.clear();
              });
              widget.onChanged();
            },
            icon: Icon(Icons.add_circle_rounded, color: p.accent),
          ),
        ],
      ),
    ];
  }

  List<Widget> _buildPollEditor(BuildContext context, ProfileBlock block) {
    final p = MozaicPalette.of(context);
    final options = ((block.data['options'] as List?) ?? []).map((e) => e.toString()).toList();

    return [
      TextField(
        controller: _pollQCtrl,
        onChanged: (_) => _commit(),
        decoration: mozaicField(context, 'Poll Question'),
      ),
      const SizedBox(height: 10),
      for (var i = 0; i < options.length; i++)
        ListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          title: Text(options[i], style: TextStyle(color: p.text)),
          trailing: IconButton(
            icon: Icon(Icons.close_rounded, size: 18, color: p.textMuted),
            onPressed: () {
              setState(() {
                options.removeAt(i);
                block.data['options'] = options;
              });
              widget.onChanged();
            },
          ),
        ),
      Row(
        children: [
          Expanded(
            child: TextField(
              controller: _pollOptCtrl,
              decoration: mozaicField(context, 'Add Poll Option'),
            ),
          ),
          IconButton(
            onPressed: () {
              if (_pollOptCtrl.text.trim().isEmpty) return;
              setState(() {
                options.add(_pollOptCtrl.text.trim());
                block.data['options'] = options;
                _pollOptCtrl.clear();
              });
              widget.onChanged();
            },
            icon: Icon(Icons.add_circle_rounded, color: p.accent),
          ),
        ],
      ),
    ];
  }
}
