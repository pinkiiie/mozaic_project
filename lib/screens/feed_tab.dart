import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../data/app_store.dart';
import '../data/media_gallery.dart';
import '../data/models.dart';
import '../data/music_catalog.dart';
import '../services/photo_upload.dart';
import '../theme.dart';
import '../widgets/avatar.dart';
import '../widgets/glass_card.dart';
import '../widgets/logo_image.dart';
import '../widgets/music_player_card.dart';
import '../widgets/post_card.dart';
import '../widgets/tab_scaffold.dart';
import '../widgets/y2k_visuals.dart';
import 'profile_screen.dart';

/// Revitalized FYP: Instagram visual culture x MySpace bulletins & music drops — zero Reels.
class FeedTab extends StatefulWidget {
  const FeedTab({super.key});

  @override
  State<FeedTab> createState() => _FeedTabState();
}

class _FeedTabState extends State<FeedTab> {
  String _mode = 'foryou'; // 'foryou' | 'following' | 'photos' | 'music' | 'saved'

  List<Post> _filteredPosts() {
    switch (_mode) {
      case 'following':
        return store.followingFeed;
      case 'photos':
        return store.feed.where((p) => p.mediaIds.isNotEmpty).toList();
      case 'music':
        return store.feed.where((p) => p.track != null).toList();
      case 'saved':
        return store.savedFeed;
      case 'foryou':
      default:
        return store.feed;
    }
  }

  void _openComposer() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _NewPostSheet(),
    );
  }

  void _openMyNoteEditor() {
    final me = store.me;
    if (me == null) return;
    final ctrl = TextEditingController(text: me.vibeNote?.text ?? '');
    String mood = me.vibeNote?.mood ?? '✦';
    MusicTrack? track = trackById(me.vibeNote?.trackId);
    const moods = ['✦', '♪', '⚡', '★', '☂', '◈', '❀'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) {
          final p = MozaicPalette.of(ctx);
          return Container(
            padding: EdgeInsets.fromLTRB(20, 14, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
            decoration: BoxDecoration(
              color: p.surfaceElevated,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              border: Border(top: BorderSide(color: p.borderStrong)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(color: p.borderStrong, borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                const SizedBox(height: 14),
                Text('Update Your Vibe Note', style: MozaicTheme.display(18, context: ctx)),
                const SizedBox(height: 6),
                Text(
                  'Shown at the top of the Feed & DMs for 24 hours.',
                  style: TextStyle(color: p.textMuted, fontSize: 13),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final m in moods)
                      ChoiceChip(
                        label: Text(m, style: const TextStyle(fontSize: 16)),
                        selected: mood == m,
                        selectedColor: p.accent,
                        showCheckmark: false,
                        onSelected: (_) => setModal(() => mood = m),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: ctrl,
                  maxLength: 55,
                  decoration: mozaicField(ctx, 'Status bubble', hint: 'What are you up to or spinning?'),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showTrackPickerSheet(ctx, initial: track);
                    if (picked != null) setModal(() => track = picked);
                  },
                  icon: const Icon(Icons.album_rounded, size: 18),
                  label: Text(track == null ? 'Attach Spotify Track' : '${track!.title} — ${track!.artist}'),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    if (me.vibeNote != null)
                      TextButton(
                        onPressed: () {
                          store.updateVibeNote('');
                          Navigator.of(ctx).pop();
                        },
                        child: const Text('Clear'),
                      ),
                    const Spacer(),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: p.accent,
                        foregroundColor: MozaicColors.contrastOn(p.accent),
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      ),
                      onPressed: () {
                        store.updateVibeNote(ctrl.text, mood: mood, trackId: track?.id ?? '');
                        Navigator.of(ctx).pop();
                      },
                      child: const Text('Post Note', style: TextStyle(fontWeight: FontWeight.w800)),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _openVibeNoteSheet(Profile person) {
    final note = person.vibeNote;
    if (note == null) return;
    final replyCtrl = TextEditingController();
    final track = trackById(note.trackId) ?? person.anthem;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final p = MozaicPalette.of(ctx);
        return Container(
          padding: EdgeInsets.fromLTRB(20, 14, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          decoration: BoxDecoration(
            color: p.surfaceElevated,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border(top: BorderSide(color: person.style.accent, width: 1.5)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(color: p.borderStrong, borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Avatar(
                    name: person.name,
                    typeName: person.typeName,
                    mediaId: person.avatarMediaId,
                    shape: person.style.avatarShape,
                    accentColor: person.style.accent,
                    showOnline: person.isOnline,
                    size: 50,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(person.name,
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: p.text)),
                        Text('@${person.username} · ${person.city}',
                            style: TextStyle(color: p.textMuted, fontSize: 13)),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => ProfileScreen(profileId: person.id)),
                      );
                    },
                    child: const Text('Visit Space'),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: person.style.accent.withValues(alpha: p.isDark ? 0.16 : 0.12),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: person.style.accent.withValues(alpha: 0.45)),
                ),
                child: Text(
                  '${note.mood}  "${note.text}"',
                  style: ProfileFonts.body(
                    person.style.bodyFont,
                    16,
                    color: p.text,
                    weight: FontWeight.w700,
                  ),
                ),
              ),
              if (track != null) ...[
                const SizedBox(height: 12),
                MusicPlayerCard(track: track, compact: true, accentOverride: person.style.accent),
              ],
              if (person.id != store.me?.id) ...[
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: replyCtrl,
                        decoration: mozaicField(ctx, 'Reply to ${person.name}\'s note...'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      style: IconButton.styleFrom(
                        backgroundColor: person.style.accent,
                        foregroundColor: MozaicColors.contrastOn(person.style.accent),
                      ),
                      onPressed: () {
                        if (replyCtrl.text.trim().isEmpty) return;
                        store.sendRichMessage(
                          toId: person.id,
                          body: replyCtrl.text,
                          replyPreview: 'Vibe Note: "${note.text}"',
                        );
                        Navigator.of(ctx).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Reply sent to ${person.name}\'s DMs')),
                        );
                      },
                      icon: const Icon(Icons.send_rounded),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = MozaicPalette.of(context);

    return TabScaffold(
      child: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final posts = _filteredPosts();
          final me = store.me;
          final notePeople = [
            if (me != null) me,
            ...store.others.where((u) => u.vibeNote != null),
          ];

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            itemCount: posts.length + 1,
            itemBuilder: (context, i) {
              if (i == 0) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Clean Top Bar: Logo — Theme Toggle + New Post
                    Row(
                      children: [
                        const LogoImage.text(width: 136),
                        const Spacer(),
                        const ThemeModeButton(compact: true),
                        const SizedBox(width: 8),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: p.accent,
                            foregroundColor: MozaicColors.contrastOn(p.accent),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            shape: const StadiumBorder(),
                          ),
                          onPressed: _openComposer,
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text('Drop', style: TextStyle(fontWeight: FontWeight.w800)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Vibe Notes / Bulletins Story Strip (Instagram Notes x MySpace Status, NO Reels)
                    SizedBox(
                      height: 118,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: notePeople.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (_, idx) {
                          final person = notePeople[idx];
                          final isMe = person.id == me?.id;
                          final note = person.vibeNote;
                          return _VibeNoteBubble(
                            person: person,
                            isMe: isMe,
                            note: note,
                            onTap: isMe ? _openMyNoteEditor : () => _openVibeNoteSheet(person),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Compact Quick Drop Prompt Bar
                    GlassCard(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                      radius: 18,
                      onTap: _openComposer,
                      child: Row(
                        children: [
                          if (me != null)
                            Avatar(
                              name: me.name,
                              typeName: me.typeName,
                              mediaId: me.avatarMediaId,
                              shape: me.style.avatarShape,
                              accentColor: me.style.accent,
                              size: 34,
                            ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Drop a photo dump, song, poll, or bulletin...',
                              style: TextStyle(color: p.textSubtle, fontSize: 13.5),
                            ),
                          ),
                          Icon(Icons.photo_library_outlined, size: 19, color: p.textMuted),
                          const SizedBox(width: 8),
                          Icon(Icons.album_outlined, size: 19, color: p.accent),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Feed Filter Segmented Controls
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _modeBtn(context, 'foryou', 'For You'),
                          const SizedBox(width: 6),
                          _modeBtn(context, 'following', 'Following'),
                          const SizedBox(width: 6),
                          _modeBtn(context, 'photos', 'Visuals'),
                          const SizedBox(width: 6),
                          _modeBtn(context, 'music', 'Music Drops'),
                          const SizedBox(width: 6),
                          _modeBtn(context, 'saved', 'Saved'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    if (posts.isEmpty)
                      GlassCard(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            Text(
                              _mode == 'saved'
                                  ? 'No saved posts yet'
                                  : 'Nothing in this feed yet',
                              style: MozaicTheme.display(17, context: context),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _mode == 'saved'
                                  ? 'Tap the bookmark icon on any post to build your moodboard archive.'
                                  : 'Drop the first post or switch back to For You.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: p.textMuted),
                            ),
                          ],
                        ),
                      ),
                  ],
                );
              }
              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: PostCard(post: posts[i - 1]),
              );
            },
          );
        },
      ),
    );
  }

  Widget _modeBtn(BuildContext context, String id, String label) {
    final p = MozaicPalette.of(context);
    final selected = _mode == id;
    return Material(
      color: selected
          ? p.accent
          : (p.isDark ? Colors.white.withValues(alpha: 0.07) : Colors.white.withValues(alpha: 0.80)),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => setState(() => _mode = id),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? p.accent : p.border,
              width: 1.1,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: selected ? MozaicColors.contrastOn(p.accent) : p.text,
            ),
          ),
        ),
      ),
    );
  }
}

class _VibeNoteBubble extends StatelessWidget {
  const _VibeNoteBubble({
    required this.person,
    required this.isMe,
    required this.note,
    required this.onTap,
  });

  final Profile person;
  final bool isMe;
  final VibeNote? note;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = MozaicPalette.of(context);
    final bubbleText = note != null
        ? '${note!.mood} ${note!.text}'
        : (isMe ? '+ vibe note' : '');

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 82,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
              constraints: const BoxConstraints(minHeight: 34, maxHeight: 40),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: p.surfaceElevated,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isMe
                      ? p.accent.withValues(alpha: 0.65)
                      : person.style.accent.withValues(alpha: 0.55),
                  width: 1.1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: person.style.accent.withValues(alpha: p.isDark ? 0.18 : 0.12),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: Text(
                bubbleText,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  height: 1.15,
                  fontWeight: FontWeight.w700,
                  color: note == null ? p.textSubtle : p.text,
                ),
              ),
            ),
            const SizedBox(height: 5),
            Avatar(
              name: person.name,
              typeName: person.typeName,
              mediaId: person.avatarMediaId,
              shape: 'starRing',
              accentColor: person.style.accent,
              showOnline: person.isOnline,
              size: 50,
            ),
            const SizedBox(height: 4),
            Text(
              isMe ? 'You' : person.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: p.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

/// Rich New Post Composer Sheet: Photo Carousel, Song Drop, Bulletin, or Vibe Poll.
class _NewPostSheet extends StatefulWidget {
  const _NewPostSheet();

  @override
  State<_NewPostSheet> createState() => _NewPostSheetState();
}

class _NewPostSheetState extends State<_NewPostSheet> {
  final _bodyCtrl = TextEditingController();
  final _locCtrl = TextEditingController();
  final _moodCtrl = TextEditingController();
  final _pollQCtrl = TextEditingController();
  final _pollOptCtrls = [
    TextEditingController(),
    TextEditingController(),
    TextEditingController(),
  ];

  String _kind = 'photo'; // 'photo' | 'song' | 'bulletin' | 'poll'
  final List<String> _selectedMedia = [];
  MusicTrack? _track;

  @override
  void dispose() {
    _bodyCtrl.dispose();
    _locCtrl.dispose();
    _moodCtrl.dispose();
    _pollQCtrl.dispose();
    for (final c in _pollOptCtrls) {
      c.dispose();
    }
    super.dispose();
  }

  void _publish() {
    store.addRichPost(
      body: _bodyCtrl.text,
      kind: _kind,
      mediaIds: _selectedMedia,
      track: _track,
      location: _locCtrl.text,
      moodTag: _moodCtrl.text,
      pollQuestion: _kind == 'poll' ? _pollQCtrl.text : '',
      pollOptions: _kind == 'poll' ? _pollOptCtrls.map((c) => c.text).toList() : const [],
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final p = MozaicPalette.of(context);
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.55,
      maxChildSize: 0.95,
      builder: (_, scrollCtrl) => Container(
        decoration: BoxDecoration(
          color: p.surfaceElevated,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border(top: BorderSide(color: p.borderStrong, width: 1.4)),
        ),
        child: ListView(
          controller: scrollCtrl,
          padding: EdgeInsets.fromLTRB(20, 12, 20, MediaQuery.of(context).viewInsets.bottom + 28),
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: p.borderStrong, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: Text('New Drop', style: MozaicTheme.display(20, context: context))),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: p.accent,
                    foregroundColor: MozaicColors.contrastOn(p.accent),
                    shape: const StadiumBorder(),
                  ),
                  onPressed: _publish,
                  child: const Text('Publish', style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'photo', label: Text('Photos')),
                ButtonSegment(value: 'song', label: Text('Song')),
                ButtonSegment(value: 'bulletin', label: Text('Bulletin')),
                ButtonSegment(value: 'poll', label: Text('Poll')),
              ],
              selected: {_kind},
              onSelectionChanged: (s) => setState(() => _kind = s.first),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _bodyCtrl,
              minLines: 2,
              maxLines: 4,
              inputFormatters: [LengthLimitingTextInputFormatter(320)],
              decoration: mozaicField(
                context,
                _kind == 'bulletin' ? 'Bulletin text (uses your profile font!)' : 'Caption',
                hint: 'Share a moment, hot take, or mixtape note...',
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _locCtrl,
                    decoration: mozaicField(context, 'Location', hint: 'e.g. Bucharest'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _moodCtrl,
                    decoration: mozaicField(context, 'Vibe label', hint: 'e.g. 35mm dump'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Attach Track
            Row(
              children: [
                Expanded(
                  child: Text('Attach Spotify Track',
                      style: TextStyle(fontWeight: FontWeight.w800, color: p.text)),
                ),
                TextButton.icon(
                  onPressed: () async {
                    final picked = await showTrackPickerSheet(context, initial: _track);
                    if (picked != null) setState(() => _track = picked);
                  },
                  icon: const Icon(Icons.album_rounded, size: 18),
                  label: Text(_track == null ? 'Pick Song' : 'Change'),
                ),
                if (_track != null)
                  IconButton(
                    onPressed: () => setState(() => _track = null),
                    icon: const Icon(Icons.close_rounded, size: 18),
                  ),
              ],
            ),
            if (_track != null) ...[
              const SizedBox(height: 6),
              MusicPlayerCard(track: _track!, compact: true),
            ],

            // Attach Photos / Visual Carousel
            if (_kind == 'photo' || _kind == 'bulletin') ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Add Visuals (${_selectedMedia.length}/4)',
                      style: TextStyle(fontWeight: FontWeight.w800, color: p.text),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _selectedMedia.length >= 4
                        ? null
                        : () async {
                            final uploaded = await pickUserPhotoAsMediaId();
                            if (uploaded != null && mounted) {
                              setState(() => _selectedMedia.add(uploaded));
                            }
                          },
                    icon: const Icon(Icons.add_photo_alternate_rounded, size: 18),
                    label: const Text('Upload Photo'),
                  ),
                ],
              ),
              if (_selectedMedia.any(isUploadedMedia)) ...[
                const SizedBox(height: 6),
                SizedBox(
                  height: 76,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _selectedMedia.where(isUploadedMedia).length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, idx) {
                      final id = _selectedMedia.where(isUploadedMedia).elementAt(idx);
                      return Stack(
                        children: [
                          SizedBox(
                            width: 76,
                            height: 76,
                            child: Y2kVisualFrame(mediaId: id, borderRadius: 12, height: 76),
                          ),
                          Positioned(
                            top: 3,
                            right: 3,
                            child: GestureDetector(
                              onTap: () => setState(() => _selectedMedia.remove(id)),
                              child: Container(
                                width: 20,
                                height: 20,
                                decoration: const BoxDecoration(color: Colors.black87, shape: BoxShape.circle),
                                child: const Icon(Icons.close_rounded, size: 13, color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
              const SizedBox(height: 8),
              SizedBox(
                height: 106,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: galleryMediaItems.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, idx) {
                    final m = galleryMediaItems[idx];
                    final chosen = _selectedMedia.contains(m.id);
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          if (chosen) {
                            _selectedMedia.remove(m.id);
                          } else if (_selectedMedia.length < 4) {
                            _selectedMedia.add(m.id);
                          }
                        });
                      },
                      child: Stack(
                        children: [
                          SizedBox(
                            width: 106,
                            height: 106,
                            child: Y2kVisualFrame(mediaId: m.id, borderRadius: 14, height: 106),
                          ),
                          if (chosen)
                            Positioned.fill(
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: p.accent, width: 3),
                                  color: p.accent.withValues(alpha: 0.25),
                                ),
                                child: const Icon(Icons.check_circle_rounded, color: Colors.white, size: 28),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],

            // Poll Builder
            if (_kind == 'poll') ...[
              const SizedBox(height: 16),
              TextField(
                controller: _pollQCtrl,
                decoration: mozaicField(context, 'Poll Question', hint: 'Ask the feed anything...'),
              ),
              const SizedBox(height: 10),
              for (int i = 0; i < _pollOptCtrls.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: TextField(
                    controller: _pollOptCtrls[i],
                    decoration: mozaicField(context, 'Option ${i + 1}'),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
