import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../data/music_catalog.dart';
import '../theme.dart';

/// Interactive Y2K MiniDisc / Spotify-style track player used on Profiles, Feed posts, and DMs.
class MusicPlayerCard extends StatefulWidget {
  const MusicPlayerCard({
    super.key,
    required this.track,
    this.compact = false,
    this.accentOverride,
  });

  final MusicTrack track;
  final bool compact;
  final Color? accentOverride;

  @override
  State<MusicPlayerCard> createState() => _MusicPlayerCardState();
}

class _MusicPlayerCardState extends State<MusicPlayerCard> with SingleTickerProviderStateMixin {
  late final AnimationController _spinCtrl;
  bool _playing = false;
  double _progress = 0.24;
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _spinCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 6));
  }

  @override
  void dispose() {
    _tick?.cancel();
    _spinCtrl.dispose();
    super.dispose();
  }

  void _togglePlay() {
    setState(() => _playing = !_playing);
    if (_playing) {
      _spinCtrl.repeat();
      _tick?.cancel();
      _tick = Timer.periodic(const Duration(milliseconds: 250), (_) {
        if (!mounted) return;
        setState(() {
          _progress += 0.008;
          if (_progress >= 1.0) _progress = 0.0;
        });
      });
    } else {
      _spinCtrl.stop();
      _tick?.cancel();
    }
  }

  String _formatCurrent() {
    final sec = (widget.track.durationSec * _progress).round();
    final m = sec ~/ 60;
    final s = (sec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final p = MozaicPalette.of(context);
    final accent = widget.accentOverride ?? widget.track.color;
    final readable = MozaicColors.readableAccent(accent, isDark: p.isDark);

    if (widget.compact) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [
              accent.withValues(alpha: p.isDark ? 0.22 : 0.16),
              widget.track.accent.withValues(alpha: p.isDark ? 0.12 : 0.10),
            ],
          ),
          border: Border.all(color: accent.withValues(alpha: 0.45), width: 1.1),
        ),
        child: Row(
          children: [
            _MiniDisc(track: widget.track, size: 38, controller: _spinCtrl),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          widget.track.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: p.text),
                        ),
                      ),
                      const SizedBox(width: 6),
                      if (_playing) _EqualizerBars(color: readable),
                    ],
                  ),
                  Text(
                    '${widget.track.artist} · Spotify',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: p.textMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              style: IconButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: MozaicColors.contrastOn(accent),
                minimumSize: const Size(36, 36),
                padding: EdgeInsets.zero,
              ),
              onPressed: _togglePlay,
              icon: Icon(_playing ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 20),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent.withValues(alpha: p.isDark ? 0.24 : 0.16),
            widget.track.accent.withValues(alpha: p.isDark ? 0.12 : 0.10),
          ],
        ),
        border: Border.all(color: accent.withValues(alpha: 0.45), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _MiniDisc(track: widget.track, size: 58, controller: _spinCtrl),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'SPOTIFY DECK · ${widget.track.bpm} BPM',
                          style: ProfileFonts.mono(10, color: readable, weight: FontWeight.w700),
                        ),
                        const SizedBox(width: 6),
                        if (_playing) _EqualizerBars(color: readable),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      widget.track.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: p.text),
                    ),
                    Text(
                      '${widget.track.artist} — ${widget.track.album}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 13, color: p.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                style: IconButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: MozaicColors.contrastOn(accent),
                  minimumSize: const Size(44, 44),
                ),
                onPressed: _togglePlay,
                icon: Icon(_playing ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 24),
              ),
            ],
          ),
          if (widget.track.vibeNote.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              '"${widget.track.vibeNote}"',
              style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: p.textMuted),
            ),
          ],
          const SizedBox(height: 6),
          Row(
            children: [
              Text(_formatCurrent(), style: ProfileFonts.mono(10, color: p.textSubtle)),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 3.5,
                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                    overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
                    activeTrackColor: readable,
                    inactiveTrackColor: p.border,
                    thumbColor: readable,
                  ),
                  child: Slider(
                    value: _progress,
                    onChanged: (v) => setState(() => _progress = v),
                  ),
                ),
              ),
              Text(widget.track.durationLabel, style: ProfileFonts.mono(10, color: p.textSubtle)),
              if (widget.track.spotifyUrl.isNotEmpty) ...[
                const SizedBox(width: 6),
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () async {
                    await Clipboard.setData(ClipboardData(text: widget.track.spotifyUrl));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Spotify link copied to clipboard')),
                      );
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(Icons.link_rounded, size: 16, color: readable),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Full interactive Profile Music / Multi-Track Playlist Deck (MySpace player x Spotify).
class ProfilePlaylistDeck extends StatefulWidget {
  const ProfilePlaylistDeck({
    super.key,
    required this.playlistTitle,
    required this.tracks,
    required this.accent,
    required this.secondary,
  });

  final String playlistTitle;
  final List<MusicTrack> tracks;
  final Color accent;
  final Color secondary;

  @override
  State<ProfilePlaylistDeck> createState() => _ProfilePlaylistDeckState();
}

class _ProfilePlaylistDeckState extends State<ProfilePlaylistDeck>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spinCtrl;
  int _index = 0;
  bool _playing = false;
  bool _expanded = false;
  double _progress = 0.18;
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _spinCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 5));
  }

  @override
  void didUpdateWidget(covariant ProfilePlaylistDeck oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_index >= widget.tracks.length) _index = 0;
  }

  @override
  void dispose() {
    _tick?.cancel();
    _spinCtrl.dispose();
    super.dispose();
  }

  void _setPlaying(bool play) {
    setState(() => _playing = play);
    if (play) {
      _spinCtrl.repeat();
      _tick?.cancel();
      _tick = Timer.periodic(const Duration(milliseconds: 250), (_) {
        if (!mounted) return;
        setState(() {
          _progress += 0.008;
          if (_progress >= 1.0) {
            _progress = 0.0;
            if (widget.tracks.length > 1) {
              _index = (_index + 1) % widget.tracks.length;
            }
          }
        });
      });
    } else {
      _spinCtrl.stop();
      _tick?.cancel();
    }
  }

  void _selectTrack(int idx) {
    setState(() {
      _index = idx;
      _progress = 0.04;
    });
    _setPlaying(true);
  }

  String _formatCurrent(MusicTrack t) {
    final sec = (t.durationSec * _progress).round();
    final m = sec ~/ 60;
    final s = (sec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    if (widget.tracks.isEmpty) return const SizedBox.shrink();
    final p = MozaicPalette.of(context);
    final track = widget.tracks[_index.clamp(0, widget.tracks.length - 1)];
    final accent = widget.accent;
    final readable = MozaicColors.readableAccent(accent, isDark: p.isDark);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent.withValues(alpha: p.isDark ? 0.22 : 0.16),
            widget.secondary.withValues(alpha: p.isDark ? 0.12 : 0.10),
          ],
        ),
        border: Border.all(color: accent.withValues(alpha: 0.48), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top playlist strip
          Row(
            children: [
              Icon(Icons.queue_music_rounded, size: 15, color: readable),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${widget.playlistTitle} · ${widget.tracks.length} ${widget.tracks.length == 1 ? 'track' : 'tracks'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ProfileFonts.mono(10.5, color: readable, weight: FontWeight.w700),
                ),
              ),
              if (_playing) _EqualizerBars(color: readable),
              if (widget.tracks.length > 1) ...[
                const SizedBox(width: 6),
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => setState(() => _expanded = !_expanded),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    child: Text(
                      _expanded ? 'Hide list' : 'Tracklist',
                      style: ProfileFonts.mono(10.5, color: p.textMuted, weight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),

          // Active MiniDisc + controls
          Row(
            children: [
              _MiniDisc(track: track, size: 60, controller: _spinCtrl),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      track.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: p.text),
                    ),
                    Text(
                      '${track.artist} — ${track.album}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 13, color: p.textMuted),
                    ),
                    if (track.vibeNote.isNotEmpty)
                      Text(
                        '"${track.vibeNote}"',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 11.5, fontStyle: FontStyle.italic, color: p.textSubtle),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Transport & Scrubber
          Row(
            children: [
              Text(_formatCurrent(track), style: ProfileFonts.mono(10, color: p.textSubtle)),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 3.5,
                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5.5),
                    overlayShape: const RoundSliderOverlayShape(overlayRadius: 11),
                    activeTrackColor: readable,
                    inactiveTrackColor: p.border,
                    thumbColor: readable,
                  ),
                  child: Slider(
                    value: _progress,
                    onChanged: (v) => setState(() => _progress = v),
                  ),
                ),
              ),
              Text(track.durationLabel, style: ProfileFonts.mono(10, color: p.textSubtle)),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.tracks.length > 1)
                IconButton(
                  onPressed: () => _selectTrack((_index - 1 + widget.tracks.length) % widget.tracks.length),
                  icon: Icon(Icons.skip_previous_rounded, color: p.text),
                  tooltip: 'Previous track',
                ),
              const SizedBox(width: 6),
              IconButton.filled(
                style: IconButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: MozaicColors.contrastOn(accent),
                  minimumSize: const Size(44, 44),
                ),
                onPressed: () => _setPlaying(!_playing),
                icon: Icon(_playing ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 24),
              ),
              const SizedBox(width: 6),
              if (widget.tracks.length > 1)
                IconButton(
                  onPressed: () => _selectTrack((_index + 1) % widget.tracks.length),
                  icon: Icon(Icons.skip_next_rounded, color: p.text),
                  tooltip: 'Next track',
                ),
              if (track.spotifyUrl.isNotEmpty) ...[
                const SizedBox(width: 10),
                TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: readable,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: track.spotifyUrl));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Spotify link copied')),
                      );
                    }
                  },
                  icon: const Icon(Icons.link_rounded, size: 16),
                  label: const Text('Spotify', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                ),
              ],
            ],
          ),

          // Expandable Tracklist Queue
          if (_expanded && widget.tracks.length > 1) ...[
            const SizedBox(height: 8),
            Divider(color: p.border, height: 1),
            const SizedBox(height: 6),
            for (int i = 0; i < widget.tracks.length; i++)
              InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => _selectTrack(i),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                  decoration: BoxDecoration(
                    color: i == _index ? accent.withValues(alpha: p.isDark ? 0.22 : 0.16) : null,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 24,
                        child: Text(
                          '0${i + 1}',
                          style: ProfileFonts.mono(
                            11,
                            color: i == _index ? readable : p.textSubtle,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          '${widget.tracks[i].title} — ${widget.tracks[i].artist}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: i == _index ? FontWeight.w800 : FontWeight.w500,
                            color: p.text,
                          ),
                        ),
                      ),
                      Text(
                        widget.tracks[i].durationLabel,
                        style: ProfileFonts.mono(10.5, color: p.textSubtle),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _MiniDisc extends StatelessWidget {
  const _MiniDisc({required this.track, required this.size, required this.controller});

  final MusicTrack track;
  final double size;
  final AnimationController controller;

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: controller,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: SweepGradient(
            colors: [
              track.color,
              Colors.white.withValues(alpha: 0.9),
              track.accent,
              track.color.withValues(alpha: 0.7),
              track.color,
            ],
          ),
          border: Border.all(color: Colors.white.withValues(alpha: 0.75), width: 1.4),
          boxShadow: [
            BoxShadow(color: track.color.withValues(alpha: 0.35), blurRadius: 10),
          ],
        ),
        child: Center(
          child: Container(
            width: size * 0.30,
            height: size * 0.30,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF0A0D1A),
              border: Border.all(color: Colors.white.withValues(alpha: 0.7), width: 1.5),
            ),
          ),
        ),
      ),
    );
  }
}

class _EqualizerBars extends StatefulWidget {
  const _EqualizerBars({required this.color});
  final Color color;

  @override
  State<_EqualizerBars> createState() => _EqualizerBarsState();
}

class _EqualizerBarsState extends State<_EqualizerBars> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 650))
      ..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) {
        final t = _ctrl.value * math.pi * 2;
        return Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (int i = 0; i < 3; i++)
              Container(
                width: 2.6,
                height: 4 + (math.sin(t + i * 1.9).abs() * 9),
                margin: const EdgeInsets.only(right: 2),
                decoration: BoxDecoration(
                  color: widget.color,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Interactive Spotify-style Track Picker Sheet (browse catalog OR paste any Spotify URL / custom song).
Future<MusicTrack?> showTrackPickerSheet(BuildContext context, {MusicTrack? initial}) {
  return showModalBottomSheet<MusicTrack?>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _TrackPickerSheet(initial: initial),
  );
}

class _TrackPickerSheet extends StatefulWidget {
  const _TrackPickerSheet({this.initial});
  final MusicTrack? initial;

  @override
  State<_TrackPickerSheet> createState() => _TrackPickerSheetState();
}

class _TrackPickerSheetState extends State<_TrackPickerSheet> {
  final _searchCtrl = TextEditingController();
  final _titleCtrl = TextEditingController();
  final _artistCtrl = TextEditingController();
  final _spotifyCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  bool _customMode = false;

  @override
  void initState() {
    super.initState();
    if (widget.initial != null && widget.initial!.isCustom) {
      _titleCtrl.text = widget.initial!.title;
      _artistCtrl.text = widget.initial!.artist;
      _spotifyCtrl.text = widget.initial!.spotifyUrl;
      _noteCtrl.text = widget.initial!.vibeNote;
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _titleCtrl.dispose();
    _artistCtrl.dispose();
    _spotifyCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = MozaicPalette.of(context);
    final query = _searchCtrl.text.trim().toLowerCase();
    final filtered = musicCatalog.where((t) {
      if (query.isEmpty) return true;
      return t.title.toLowerCase().contains(query) ||
          t.artist.toLowerCase().contains(query) ||
          t.genre.toLowerCase().contains(query);
    }).toList();

    return DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.5,
      maxChildSize: 0.94,
      builder: (_, scrollCtrl) => Container(
        decoration: BoxDecoration(
          color: p.surfaceElevated,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border(top: BorderSide(color: p.borderStrong, width: 1.4)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: p.borderStrong, borderRadius: BorderRadius.circular(2)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text('Add Music', style: MozaicTheme.display(20, context: context)),
                  ),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: false, label: Text('Catalog')),
                      ButtonSegment(value: true, label: Text('Spotify Link')),
                    ],
                    selected: {_customMode},
                    onSelectionChanged: (s) => setState(() => _customMode = s.first),
                  ),
                ],
              ),
            ),
            if (!_customMode) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (_) => setState(() {}),
                  decoration: mozaicField(
                    context,
                    'Search songs, artists, or genres',
                    prefixIcon: const Icon(Icons.search_rounded),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: ListView.separated(
                  controller: scrollCtrl,
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) {
                    final track = filtered[i];
                    final selected = widget.initial?.id == track.id;
                    return Material(
                      color: selected
                          ? track.color.withValues(alpha: p.isDark ? 0.22 : 0.16)
                          : (p.isDark
                              ? Colors.white.withValues(alpha: 0.05)
                              : Colors.black.withValues(alpha: 0.03)),
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => Navigator.of(context).pop(track),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          child: Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: SweepGradient(
                                    colors: [track.color, Colors.white, track.accent, track.color],
                                  ),
                                ),
                                child: Center(
                                  child: Container(
                                    width: 12,
                                    height: 12,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Color(0xFF0A0D1A),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      track.title,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 15,
                                        color: p.text,
                                      ),
                                    ),
                                    Text(
                                      '${track.artist} · ${track.genre} · ${track.durationLabel}',
                                      style: TextStyle(fontSize: 12, color: p.textMuted),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                selected ? Icons.check_circle_rounded : Icons.add_circle_outline_rounded,
                                color: selected ? p.accent : p.textMuted,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ] else
              Expanded(
                child: ListView(
                  controller: scrollCtrl,
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  children: [
                    Text(
                      'Paste any Spotify track or playlist link and give it a title & artist to add it to your profile deck.',
                      style: TextStyle(color: p.textMuted, fontSize: 14, height: 1.4),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _spotifyCtrl,
                      decoration: mozaicField(
                        context,
                        'Spotify Track or Playlist URL (optional)',
                        hint: 'https://open.spotify.com/track/...',
                        prefixIcon: const Icon(Icons.link_rounded),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _titleCtrl,
                      decoration: mozaicField(context, 'Song / Playlist Title', hint: 'e.g. Genesis'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _artistCtrl,
                      decoration: mozaicField(context, 'Artist / Curator', hint: 'e.g. Grimes'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _noteCtrl,
                      decoration: mozaicField(
                        context,
                        'Vibe caption (optional)',
                        hint: 'e.g. 3am bus ride soundtrack',
                      ),
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: p.accent,
                        foregroundColor: MozaicColors.contrastOn(p.accent),
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: () {
                        final track = buildCustomSpotifyTrack(
                          title: _titleCtrl.text,
                          artist: _artistCtrl.text,
                          spotifyUrl: _spotifyCtrl.text,
                          vibeNote: _noteCtrl.text,
                        );
                        Navigator.of(context).pop(track);
                      },
                      child: const Text('Add to Playlist', style: TextStyle(fontWeight: FontWeight.w800)),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
