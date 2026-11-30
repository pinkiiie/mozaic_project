import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../data/app_store.dart';
import '../data/media_gallery.dart';
import '../data/models.dart';
import '../quiz/personality.dart';
import '../services/photo_upload.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/avatar.dart';
import '../widgets/glass_card.dart';
import '../widgets/mosaic_tiles.dart';
import '../widgets/mozaic_buttons.dart';
import '../widgets/music_player_card.dart';
import '../widgets/post_card.dart';
import '../widgets/tab_scaffold.dart';
import '../widgets/y2k_visuals.dart';
import 'about_you_screen.dart';
import 'card_screen.dart';
import 'customize_screen.dart';
import 'match_tab.dart';
import 'post_screen.dart';

/// Someone else's profile (or your own), opened from feed, matches, top friends, or DMs.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.profileId});

  final String profileId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ProfileView(
        profileId: profileId,
        isMe: store.me?.id == profileId,
        showBack: true,
      ),
    );
  }
}

/// Full MySpace x Instagram customizable profile view supporting:
/// - Uploaded profile picture (1-tap camera badge for own profile!)
/// - User-defined custom palette (up to 5 hex/color-picker colors)
/// - Custom Display & Body Google Fonts
/// - Multi-track Profile Playlist / Spotify MiniDisc Deck
/// - Polaroid / Film Strip / Grid Photo Decorations + Pinned Stickers + Marquee Ticker
/// - Drag-ordered custom blocks, Instagram visual archive, and Guestbook Wall.
class ProfileView extends StatefulWidget {
  const ProfileView({
    super.key,
    required this.profileId,
    required this.isMe,
    this.showBack = false,
  });

  final String profileId;
  final bool isMe;
  final bool showBack;

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  int _section = 0; // 0 = MySpace Space | 1 = Posts Grid & Feed | 2 = Guestbook Wall
  final _wallCtrl = TextEditingController();
  String _selectedSticker = '';

  @override
  void dispose() {
    _wallCtrl.dispose();
    super.dispose();
  }

  Future<void> _quickUploadAvatar() async {
    final uploaded = await pickUserPhotoAsMediaId();
    if (uploaded != null) {
      store.updateAvatar(uploaded);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile picture updated!')),
        );
      }
    }
  }

  void _signWall(String targetId) {
    if (_wallCtrl.text.trim().isEmpty) return;
    store.addGuestbookEntry(targetId, _wallCtrl.text, stickerId: _selectedSticker);
    _wallCtrl.clear();
    setState(() => _selectedSticker = '');
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final p = store.profileById(widget.profileId);
        if (p == null) return const Center(child: Text('Profile not found.'));

        final pal = MozaicPalette.of(context);
        final st = p.style;
        final accent = st.accent;
        final readableAccent = MozaicColors.readableAccent(accent, isDark: pal.isDark);
        final posts = store.postsBy(p.id);

        return TabScaffold(
          glows: st.glows,
          pattern: st.bgPattern,
          customBaseColor: st.customBg,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              // Top utility bar
              Row(
                children: [
                  if (widget.showBack)
                    IconButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: pal.text),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: Text(
                        '@${p.username}',
                        style: ProfileFonts.mono(13, color: readableAccent, weight: FontWeight.w700),
                      ),
                    ),
                  const Spacer(),
                  const ThemeModeButton(compact: true),
                  if (widget.isMe) ...[
                    const SizedBox(width: 8),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: accent,
                        foregroundColor: MozaicColors.contrastOn(accent),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                        shape: const StadiumBorder(),
                      ),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const CustomizeScreen()),
                      ),
                      icon: const Icon(Icons.palette_outlined, size: 17),
                      label: const Text('Customize', style: TextStyle(fontWeight: FontWeight.w800)),
                    ),
                  ],
                ],
              ),

              // Optional Y2K Scrolling MySpace Marquee Ticker
              if (st.marqueeText.trim().isNotEmpty) ...[
                const SizedBox(height: 8),
                Y2kMarqueeStrip(
                  text: st.marqueeText,
                  accent: accent,
                  secondary: st.secondary,
                ),
              ],
              const SizedBox(height: 10),

              // Custom Hero Header (Banner / Centered / Editorial)
              _buildHero(context, p),
              const SizedBox(height: 12),

              // Action Row
              if (widget.isMe)
                _buildMyActions(context, p)
              else
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ConnectButton(profileId: p.id),
                    const SizedBox(width: 10),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: pal.text,
                        side: BorderSide(color: pal.borderStrong),
                        shape: const StadiumBorder(),
                      ),
                      onPressed: () => setState(() => _section = 2),
                      icon: const Icon(Icons.edit_note_rounded, size: 18),
                      label: const Text('Sign Wall', style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
              const SizedBox(height: 16),

              // Clean 3-tab Profile Switcher (Space / Posts / Wall)
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: pal.isDark
                      ? Colors.white.withValues(alpha: 0.06)
                      : Colors.white.withValues(alpha: 0.78),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: pal.border),
                ),
                child: Row(
                  children: [
                    _tabBtn(context, 0, 'My Space', accent),
                    _tabBtn(context, 1, 'Posts (${posts.length})', accent),
                    _tabBtn(context, 2, 'Wall (${p.guestbook.length})', accent),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Tab 0: Fully Customized MySpace Blocks
              if (_section == 0) ...[
                for (final block in p.customBlocks.where((b) => b.visible))
                  ..._buildBlock(context, p, block),
                if (widget.isMe) ..._buildFooter(context),
              ],

              // Tab 1: Instagram-style Visual Grid + Feed Posts
              if (_section == 1) ..._buildPostsTab(context, p, posts),

              // Tab 2: Full Interactive MySpace Guestbook Wall
              if (_section == 2) ..._buildGuestbookTab(context, p),
            ],
          ),
        );
      },
    );
  }

  Widget _tabBtn(BuildContext context, int idx, String label, Color accent) {
    final pal = MozaicPalette.of(context);
    final active = _section == idx;
    return Expanded(
      child: Material(
        color: active ? accent : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => setState(() => _section = idx),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: active ? MozaicColors.contrastOn(accent) : pal.textMuted,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _interactiveAvatar(Profile p, double size) {
    final avatar = Avatar(
      name: p.name,
      typeName: p.typeName,
      mediaId: p.avatarMediaId,
      shape: p.style.avatarShape,
      accentColor: p.style.accent,
      showOnline: p.isOnline,
      size: size,
    );
    if (!widget.isMe) return avatar;

    return GestureDetector(
      onTap: _quickUploadAvatar,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          avatar,
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: p.style.accent,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 6)],
              ),
              child: Icon(
                Icons.camera_alt_rounded,
                size: 14,
                color: MozaicColors.contrastOn(p.style.accent),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _paletteRibbon(ProfileStyle st) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final c in st.palette)
          Container(
            width: 14,
            height: 6,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: c,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 0.6),
            ),
          ),
      ],
    );
  }

  Widget _pinnedStickersRow(ProfileStyle st, {WrapAlignment align = WrapAlignment.center}) {
    if (st.pinnedStickers.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        alignment: align,
        children: [
          for (final id in st.pinnedStickers) Y2kStickerBadge(stickerId: id, compact: true),
        ],
      ),
    );
  }

  Widget _buildHero(BuildContext context, Profile p) {
    final pal = MozaicPalette.of(context);
    final st = p.style;
    final accent = st.accent;
    final secondary = st.secondary;
    final readableAccent = MozaicColors.readableAccent(accent, isDark: pal.isDark);
    final meta = [
      '@${p.username}',
      if (p.pronouns.trim().isNotEmpty) p.pronouns,
      if (p.city.trim().isNotEmpty) p.city,
    ].join(' · ');

    if (st.headerLayout == 'editorial') {
      return GlassCard(
        padding: const EdgeInsets.all(20),
        radius: st.cornerRadius,
        cardStyle: st.cardStyle,
        windowTitle: '${p.username} // profile',
        accentColor: accent,
        opacityOverride: st.cardOpacity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _interactiveAvatar(p, 78),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.name,
                        style: ProfileFonts.display(st.displayFont, 24, color: pal.text),
                      ),
                      const SizedBox(height: 3),
                      Text(meta, style: TextStyle(color: pal.textMuted, fontSize: 13)),
                      const SizedBox(height: 6),
                      Text(
                        '${p.typeName}${p.badge.isNotEmpty ? ' · ${p.badge}' : ''}',
                        style: ProfileFonts.mono(11.5, color: readableAccent, weight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      _paletteRibbon(st),
                    ],
                  ),
                ),
              ],
            ),
            if (p.statusLine.trim().isNotEmpty) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: pal.isDark ? 0.14 : 0.10),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: accent.withValues(alpha: 0.35)),
                ),
                child: Text(
                  'Status: ${p.statusLine}',
                  style: ProfileFonts.body(st.bodyFont, 13, color: pal.text),
                ),
              ),
            ],
            const SizedBox(height: 12),
            Text(
              descriptionForType(p.typeName),
              style: ProfileFonts.body(st.bodyFont, 14, color: pal.textMuted),
            ),
            _pinnedStickersRow(st, align: WrapAlignment.start),
          ],
        ),
      );
    }

    // 'banner' or 'centered'
    final hasBanner = st.headerLayout == 'banner' && st.coverMediaId.isNotEmpty;
    final gradColors = st.palette.length >= 2
        ? (pal.isDark
            ? [...st.palette.take(3)]
            : st.palette.take(3).map((c) => MozaicColors.readableAccent(c, isDark: false)).toList())
        : [readableAccent, secondary];

    return GlassCard(
      padding: EdgeInsets.zero,
      radius: st.cornerRadius,
      cardStyle: st.cardStyle,
      windowTitle: '${p.username} // space',
      accentColor: accent,
      opacityOverride: st.cardOpacity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hasBanner)
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.bottomCenter,
              children: [
                Y2kVisualFrame(
                  mediaId: st.coverMediaId,
                  borderRadius: 0,
                  height: 142,
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          (pal.isDark ? Colors.black : Colors.white).withValues(alpha: 0.45),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: -40,
                  child: _interactiveAvatar(p, 86),
                ),
              ],
            ),
          Padding(
            padding: EdgeInsets.fromLTRB(20, hasBanner ? 48 : 22, 20, 20),
            child: Column(
              children: [
                if (!hasBanner) ...[
                  _interactiveAvatar(p, 86),
                  const SizedBox(height: 12),
                ],
                Text(
                  p.name,
                  textAlign: TextAlign.center,
                  style: ProfileFonts.display(st.displayFont, 24, color: pal.text),
                ),
                const SizedBox(height: 3),
                Text(meta, textAlign: TextAlign.center, style: TextStyle(color: pal.textMuted, fontSize: 13)),
                const SizedBox(height: 8),
                _paletteRibbon(st),
                const SizedBox(height: 10),
                ShaderMask(
                  shaderCallback: (rect) => LinearGradient(colors: gradColors).createShader(rect),
                  child: Text(
                    p.typeName,
                    textAlign: TextAlign.center,
                    style: ProfileFonts.display(st.displayFont, 22, color: Colors.white),
                  ),
                ),
                if (p.statusLine.trim().isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    '✦  ${p.statusLine}',
                    textAlign: TextAlign.center,
                    style: ProfileFonts.mono(11.5, color: readableAccent),
                  ),
                ],
                const SizedBox(height: 10),
                Text(
                  descriptionForType(p.typeName),
                  textAlign: TextAlign.center,
                  style: ProfileFonts.body(st.bodyFont, 14, color: pal.textMuted),
                ),
                _pinnedStickersRow(st),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMyActions(BuildContext context, Profile p) {
    return Row(
      children: [
        Expanded(
          child: PrimaryButton(
            label: 'Profile Studio',
            icon: Icons.auto_fix_high_rounded,
            accentColor: p.style.accent,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const CustomizeScreen()),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SecondaryButton(
          label: 'Info',
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AboutYouScreen(isEdit: true)),
          ),
        ),
        const SizedBox(width: 8),
        SecondaryButton(
          label: 'Card',
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const CardScreen()),
          ),
        ),
      ],
    );
  }

  Widget _blockFrame(BuildContext context, Profile p, ProfileBlock block, Widget content) {
    final pal = MozaicPalette.of(context);
    final st = p.style;
    final accent = block.accent ?? st.accent;
    final readable = MozaicColors.readableAccent(accent, isDark: pal.isDark);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        radius: st.cornerRadius,
        cardStyle: st.cardStyle,
        windowTitle: block.title,
        accentColor: accent,
        opacityOverride: st.cardOpacity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (st.cardStyle != 'window') ...[
              Text(
                block.title,
                style: ProfileFonts.display(st.displayFont, 16.5, color: readable),
              ),
              const SizedBox(height: 10),
            ],
            content,
          ],
        ),
      ),
    );
  }

  List<Widget> _buildBlock(BuildContext context, Profile p, ProfileBlock block) {
    final pal = MozaicPalette.of(context);
    final st = p.style;
    final accent = block.accent ?? st.accent;
    final readable = MozaicColors.readableAccent(accent, isDark: pal.isDark);

    switch (block.type) {
      case 'anthem':
        if (p.playlist.isEmpty) {
          if (!widget.isMe) return [];
          return [
            _blockFrame(
              context,
              p,
              block,
              Text(
                'Add a song or build a Spotify playlist in Profile Studio so visitors can spin your tracks.',
                style: ProfileFonts.body(st.bodyFont, 14, color: pal.textMuted),
              ),
            ),
          ];
        }
        return [
          _blockFrame(
            context,
            p,
            block,
            ProfilePlaylistDeck(
              playlistTitle: p.playlistTitle,
              tracks: p.playlist,
              accent: accent,
              secondary: st.secondary,
            ),
          ),
        ];

      case 'about':
        if (p.bio.trim().isEmpty && !widget.isMe) return [];
        return [
          _blockFrame(
            context,
            p,
            block,
            Text(
              p.bio.trim().isEmpty ? 'Add your manifesto in Info.' : p.bio,
              style: ProfileFonts.body(st.bodyFont, 15, color: pal.text, height: 1.5),
            ),
          ),
        ];

      case 'top_friends':
        final friends = p.topFriends
            .map((id) => store.profileById(id))
            .whereType<Profile>()
            .toList();
        if (friends.isEmpty && !widget.isMe) return [];
        return [
          _blockFrame(
            context,
            p,
            block,
            friends.isEmpty
                ? Text(
                    'Pick your Top Friends in Profile Studio.',
                    style: ProfileFonts.body(st.bodyFont, 14, color: pal.textMuted),
                  )
                : GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 0.78,
                    ),
                    itemCount: friends.length,
                    itemBuilder: (_, idx) {
                      final f = friends[idx];
                      return GestureDetector(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => ProfileScreen(profileId: f.id)),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Avatar(
                              name: f.name,
                              typeName: f.typeName,
                              mediaId: f.avatarMediaId,
                              shape: f.style.avatarShape,
                              accentColor: f.style.accent,
                              showOnline: f.isOnline,
                              size: 52,
                            ),
                            const SizedBox(height: 5),
                            Text(
                              f.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: pal.text,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ];

      case 'scrapbook':
        final mediaIds = ((block.data['mediaIds'] as List?) ?? [])
            .map((e) => e.toString())
            .toList();
        final caption = (block.data['caption'] as String?) ?? '';
        final layout = (block.data['layout'] as String?) ?? 'polaroid';
        if (mediaIds.isEmpty && !widget.isMe) return [];
        return [
          _blockFrame(
            context,
            p,
            block,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (mediaIds.isEmpty)
                  Text(
                    'Upload pictures or pick Y2K aesthetics in Profile Studio > Blocks.',
                    style: TextStyle(color: pal.textMuted),
                  )
                else if (layout == 'polaroid')
                  _buildPolaroidCollage(context, mediaIds, accent)
                else if (layout == 'filmstrip')
                  _buildFilmStrip(context, mediaIds, accent)
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: mediaIds.length == 1 || layout == 'hero' ? 1 : 2,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                      childAspectRatio: mediaIds.length == 1 || layout == 'hero' ? 1.45 : 1.15,
                    ),
                    itemCount: mediaIds.length,
                    itemBuilder: (_, idx) => Y2kVisualFrame(
                      mediaId: mediaIds[idx],
                      borderRadius: (st.cornerRadius - 8).clamp(6, 18),
                    ),
                  ),
                if (caption.trim().isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(caption, style: ProfileFonts.mono(11.5, color: pal.textMuted)),
                ],
              ],
            ),
          ),
        ];

      case 'custom_note':
        final text = (block.data['text'] as String?) ?? '';
        if (text.trim().isEmpty && !widget.isMe) return [];
        return [
          _blockFrame(
            context,
            p,
            block,
            Text(
              text.trim().isEmpty ? 'Tap Profile Studio > Blocks to write anything here.' : text,
              style: ProfileFonts.body(st.bodyFont, 15, color: pal.text, height: 1.5),
            ),
          ),
        ];

      case 'obsessions':
        final rawItems = (block.data['items'] as List?) ?? [];
        if (rawItems.isEmpty && !widget.isMe) return [];
        return [
          _blockFrame(
            context,
            p,
            block,
            Column(
              children: [
                for (final item in rawItems)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 86,
                          child: Text(
                            ((item as Map)['label'] ?? '').toString(),
                            style: ProfileFonts.mono(11.5, color: readable, weight: FontWeight.w700),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            (item['value'] ?? '').toString(),
                            style: ProfileFonts.body(st.bodyFont, 14, color: pal.text),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ];

      case 'links':
        final rawLinks = (block.data['links'] as List?) ?? [];
        if (rawLinks.isEmpty && !widget.isMe) return [];
        return [
          _blockFrame(
            context,
            p,
            block,
            Column(
              children: [
                for (final item in rawLinks)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Material(
                      color: accent.withValues(alpha: pal.isDark ? 0.14 : 0.10),
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () async {
                          final url = (item['url'] ?? '').toString();
                          await Clipboard.setData(ClipboardData(text: url));
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Copied $url')),
                            );
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                          child: Row(
                            children: [
                              Icon(Icons.north_east_rounded, size: 17, color: readable),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      ((item as Map)['label'] ?? '').toString(),
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: pal.text,
                                        fontSize: 14,
                                      ),
                                    ),
                                    Text(
                                      (item['url'] ?? '').toString(),
                                      style: ProfileFonts.mono(11, color: pal.textMuted),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(Icons.copy_rounded, size: 15, color: pal.textSubtle),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ];

      case 'poll':
        final question = (block.data['question'] as String?) ?? '';
        final options = ((block.data['options'] as List?) ?? []).map((e) => e.toString()).toList();
        final votes = Map<String, dynamic>.from((block.data['votes'] as Map?) ?? {});
        if (options.isEmpty) return [];
        final myVote = store.me != null ? (votes[store.me!.id] as num?)?.toInt() : null;
        final total = votes.length;

        return [
          _blockFrame(
            context,
            p,
            block,
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (question.isNotEmpty) ...[
                  Text(
                    question,
                    style: ProfileFonts.body(st.bodyFont, 15, color: pal.text, weight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                ],
                for (int i = 0; i < options.length; i++)
                  Builder(builder: (_) {
                    final count = votes.values.where((v) => (v as num?)?.toInt() == i).length;
                    final pct = total == 0 ? 0.0 : count / total;
                    final chosen = myVote == i;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 7),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => store.voteProfilePoll(p.id, block.id, i),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Stack(
                            children: [
                              if (myVote != null)
                                Positioned.fill(
                                  child: FractionallySizedBox(
                                    alignment: Alignment.centerLeft,
                                    widthFactor: pct.clamp(0.04, 1.0),
                                    child: Container(
                                      color: accent.withValues(alpha: chosen ? 0.32 : 0.14),
                                    ),
                                  ),
                                ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: chosen ? readable : pal.border),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        options[i],
                                        style: TextStyle(
                                          color: pal.text,
                                          fontWeight: chosen ? FontWeight.w800 : FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    if (myVote != null)
                                      Text(
                                        '${(pct * 100).round()}%',
                                        style: ProfileFonts.mono(11.5, color: readable),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                Text('$total votes', style: TextStyle(fontSize: 11.5, color: pal.textSubtle)),
              ],
            ),
          ),
        ];

      case 'mosaic':
        return [
          _blockFrame(
            context,
            p,
            block,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MosaicTiles(scores: p.scores, size: 28),
                const SizedBox(height: 10),
                Text(
                  'Top traits: ${p.topTraits.map((t) => t.label).join(' · ')}',
                  style: TextStyle(color: pal.textMuted, fontSize: 13),
                ),
              ],
            ),
          ),
        ];

      case 'interests':
        if (p.interests.isEmpty && !widget.isMe) return [];
        return [
          _blockFrame(
            context,
            p,
            block,
            p.interests.isEmpty
                ? Text('Add custom tags in Info.', style: TextStyle(color: pal.textMuted))
                : Text(
                    p.interests.map((e) => '#${e.toLowerCase().replaceAll(' ', '_')}').join('   '),
                    style: ProfileFonts.mono(13, color: readable, weight: FontWeight.w700),
                  ),
          ),
        ];

      case 'quote':
        final quote = (block.data['quote'] as String?) ?? '';
        if (quote.trim().isEmpty && !widget.isMe) return [];
        return [
          _blockFrame(
            context,
            p,
            block,
            Text(
              quote.trim().isEmpty ? 'Add a lyric or quote in Profile Studio.' : '"$quote"',
              style: ProfileFonts.body(
                st.bodyFont,
                17,
                color: pal.text,
                fontStyle: FontStyle.italic,
                weight: FontWeight.w600,
              ),
            ),
          ),
        ];

      case 'guestbook':
        return [
          _blockFrame(
            context,
            p,
            block,
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (p.guestbook.isEmpty)
                  Text('No wall notes yet. Be the first to sign!', style: TextStyle(color: pal.textMuted))
                else
                  for (final entry in p.guestbook.take(2))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _guestbookRow(context, entry),
                    ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => setState(() => _section = 2),
                    child: Text(
                      p.guestbook.length > 2
                          ? 'View all ${p.guestbook.length} & sign wall →'
                          : 'Sign ${p.name}\'s Wall →',
                      style: TextStyle(fontWeight: FontWeight.w800, color: readable),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ];

      default:
        return [];
    }
  }

  /// Tilted Polaroid frames with translucent holographic tape strips!
  Widget _buildPolaroidCollage(BuildContext context, List<String> mediaIds, Color accent) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: mediaIds.length == 1 ? 1 : 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 14,
        childAspectRatio: mediaIds.length == 1 ? 1.25 : 0.86,
      ),
      itemCount: mediaIds.length,
      itemBuilder: (_, idx) {
        final angle = idx.isEven ? -0.025 : 0.028;
        final item = mediaById(mediaIds[idx]);
        final label = isUploadedMedia(mediaIds[idx]) ? 'SNAP 0${idx + 1}' : (item?.label ?? 'FRAME 0${idx + 1}');
        return Transform.rotate(
          angle: angle,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(7, 7, 7, 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFDFDFF),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0x330D1022)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.22),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: Y2kVisualFrame(
                        mediaId: mediaIds[idx],
                        borderRadius: 3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: ProfileFonts.mono(
                        10,
                        color: MozaicColors.lightInk.withValues(alpha: 0.78),
                        weight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: -6,
                child: Transform.rotate(
                  angle: -angle * 1.5,
                  child: Container(
                    width: 46,
                    height: 12,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Horizontal 35mm contact sheet film strip!
  Widget _buildFilmStrip(BuildContext context, List<String> mediaIds, Color accent) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0C14),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withValues(alpha: 0.5)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (int i = 0; i < 12; i++)
                Container(
                  width: 10,
                  height: 6,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 126,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              itemCount: mediaIds.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, idx) => SizedBox(
                width: 146,
                child: Y2kVisualFrame(mediaId: mediaIds[idx], borderRadius: 4, height: 126),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (int i = 0; i < 12; i++)
                Container(
                  width: 10,
                  height: 6,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _buildPostsTab(BuildContext context, Profile p, List<Post> posts) {
    final pal = MozaicPalette.of(context);
    final photoPosts = posts.where((post) => post.mediaIds.isNotEmpty).toList();

    return [
      if (photoPosts.isNotEmpty) ...[
        Text('Visual Archive', style: ProfileFonts.display(p.style.displayFont, 16, color: pal.text)),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 6,
            mainAxisSpacing: 6,
          ),
          itemCount: photoPosts.length,
          itemBuilder: (_, idx) {
            final post = photoPosts[idx];
            return GestureDetector(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => PostScreen(postId: post.id)),
              ),
              child: Y2kVisualFrame(mediaId: post.mediaIds.first, borderRadius: 12),
            );
          },
        ),
        const SizedBox(height: 18),
      ],
      if (posts.isEmpty)
        GlassCard(
          child: Text('No posts yet.', style: TextStyle(color: pal.textMuted)),
        )
      else
        for (final post in posts)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: PostCard(post: post),
          ),
    ];
  }

  List<Widget> _buildGuestbookTab(BuildContext context, Profile p) {
    final pal = MozaicPalette.of(context);
    final accent = p.style.accent;
    return [
      GlassCard(
        radius: p.style.cornerRadius,
        cardStyle: p.style.cardStyle,
        windowTitle: 'SIGN_GUESTBOOK',
        accentColor: accent,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Leave a public note on ${p.name}\'s Wall',
              style: TextStyle(fontWeight: FontWeight.w800, color: pal.text, fontSize: 15),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _wallCtrl,
              maxLines: 2,
              decoration: mozaicField(context, 'Write something nice...', focusColor: accent),
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final st in y2kStickers)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => setState(() {
                          _selectedSticker = _selectedSticker == st.id ? '' : st.id;
                        }),
                        child: Opacity(
                          opacity: _selectedSticker == st.id ? 1.0 : 0.55,
                          child: Y2kStickerBadge(stickerId: st.id, compact: true),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: PrimaryButton(
                label: 'Sign Wall',
                accentColor: accent,
                onPressed: () => _signWall(p.id),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      if (p.guestbook.isEmpty)
        GlassCard(
          child: Text(
            'Nobody has signed this guestbook yet.',
            style: TextStyle(color: pal.textMuted),
          ),
        )
      else
        for (final entry in p.guestbook)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: GlassCard(
              padding: const EdgeInsets.all(14),
              radius: p.style.cornerRadius,
              child: _guestbookRow(context, entry),
            ),
          ),
    ];
  }

  Widget _guestbookRow(BuildContext context, GuestbookEntry entry) {
    final pal = MozaicPalette.of(context);
    final author = store.profileById(entry.authorId);
    final name = author?.name ?? 'Visitor';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: author == null
              ? null
              : () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => ProfileScreen(profileId: author.id)),
                  ),
          child: Avatar(
            name: name,
            typeName: author?.typeName ?? '',
            mediaId: author?.avatarMediaId ?? '',
            shape: author?.style.avatarShape ?? 'circle',
            accentColor: author?.style.accent,
            size: 38,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(name, style: TextStyle(fontWeight: FontWeight.w800, color: pal.text, fontSize: 13.5)),
                  const SizedBox(width: 6),
                  Text(timeAgo(entry.createdAt), style: TextStyle(color: pal.textSubtle, fontSize: 12)),
                ],
              ),
              const SizedBox(height: 4),
              Text(entry.body, style: TextStyle(color: pal.text, fontSize: 14, height: 1.4)),
              if (entry.stickerId.isNotEmpty) ...[
                const SizedBox(height: 8),
                Y2kStickerBadge(stickerId: entry.stickerId, compact: true),
              ],
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _buildFooter(BuildContext context) {
    final pal = MozaicPalette.of(context);
    return [
      const SizedBox(height: 8),
      Row(
        children: [
          Expanded(child: SecondaryButton(label: 'Log out', onPressed: store.logOut)),
          const SizedBox(width: 10),
          TextButton(
            onPressed: () => _confirmReset(context),
            child: Text('Reset demo', style: TextStyle(color: pal.textMuted)),
          ),
        ],
      ),
    ];
  }

  Future<void> _confirmReset(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset demo data?'),
        content: const Text(
          'This restores the 12 Y2K demo profiles, posts, and chats and clears custom edits.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Reset')),
        ],
      ),
    );
    if (ok == true) store.resetDemoData();
  }
}
