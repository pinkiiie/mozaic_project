import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import '../data/media_gallery.dart';
import '../data/models.dart';
import '../profile_theme.dart';
import '../services/photo_upload.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/aurora_background.dart';
import '../widgets/avatar.dart';
import '../widgets/music_player_card.dart';
import '../widgets/y2k_visuals.dart';
import 'profile_screen.dart';

/// Rich Instagram DM x Y2K MSN Messenger Chat Screen:
/// - Custom per-chat gradient themes (Liquid Chrome, Cyber Mint, Vapor Orchid, Ice Prism, Sunset Disc)
/// - MSN-style Vibe Ping / Nudge with screen shake animation
/// - Emoji reactions & quoted reply-to threads
/// - `+` Rich Attachment Tray: Spotify Track, Upload/Gallery Photo, Y2K Sticker, Share Mozaic Card
/// - Interactive Voice Note Recorder & playable waveform bubbles
/// - Animated Typing Indicator
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.otherId});

  final String otherId;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with TickerProviderStateMixin {
  final _input = TextEditingController();
  final _scroll = ScrollController();

  late final AnimationController _shakeCtrl;
  Message? _replyingTo;
  bool _recordingVoice = false;
  int _recordSeconds = 0;
  Timer? _recordTimer;
  int _lastCount = 0;

  @override
  void initState() {
    super.initState();
    _shakeCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
    store.addListener(_onStoreUpdate);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      store.markRead(widget.otherId);
      _scrollToBottom();
    });
  }

  @override
  void dispose() {
    store.removeListener(_onStoreUpdate);
    _recordTimer?.cancel();
    _shakeCtrl.dispose();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onStoreUpdate() {
    if (!mounted) return;
    final count = store.messagesWith(widget.otherId).length;
    if (count > _lastCount) {
      _lastCount = count;
      store.markRead(widget.otherId);
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
    }
    setState(() {});
  }

  void _scrollToBottom() {
    if (!_scroll.hasClients) return;
    _scroll.animateTo(
      _scroll.position.maxScrollExtent + 120,
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOut,
    );
  }

  void _sendText() {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    store.sendRichMessage(
      toId: widget.otherId,
      body: text,
      kind: 'text',
      replyToId: _replyingTo?.id ?? '',
      replyPreview: _replyingTo?.inboxPreview ?? '',
    );
    _input.clear();
    setState(() => _replyingTo = null);
  }

  void _sendNudge() {
    _shakeCtrl.forward(from: 0);
    store.sendRichMessage(
      toId: widget.otherId,
      body: 'sent a Vibe Ping!',
      kind: 'nudge',
    );
  }

  void _toggleVoiceRecord() {
    if (_recordingVoice) {
      _recordTimer?.cancel();
      final secs = _recordSeconds.clamp(1, 59);
      setState(() {
        _recordingVoice = false;
        _recordSeconds = 0;
      });
      store.sendRichMessage(
        toId: widget.otherId,
        kind: 'voice',
        voiceSeconds: secs,
        replyToId: _replyingTo?.id ?? '',
        replyPreview: _replyingTo?.inboxPreview ?? '',
      );
      setState(() => _replyingTo = null);
    } else {
      setState(() {
        _recordingVoice = true;
        _recordSeconds = 1;
      });
      _recordTimer?.cancel();
      _recordTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        setState(() => _recordSeconds++);
      });
    }
  }

  Future<void> _openThemePicker() async {
    final pal = MozaicPalette.of(context);
    final current = store.chatThemeFor(widget.otherId);
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 26),
        decoration: BoxDecoration(
          color: pal.surfaceElevated,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border(top: BorderSide(color: pal.borderStrong, width: 1.4)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: pal.borderStrong, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 14),
            Text('Chat Theme', style: MozaicTheme.display(20, context: context)),
            const SizedBox(height: 12),
            for (final theme in chatThemes)
              ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                leading: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(colors: theme.bubbleGradient),
                  ),
                ),
                title: Text(theme.name, style: TextStyle(fontWeight: FontWeight.w800, color: pal.text)),
                trailing: current == theme.id
                    ? Icon(Icons.check_circle_rounded, color: theme.accent)
                    : null,
                onTap: () {
                  store.setChatTheme(widget.otherId, theme.id);
                  Navigator.of(context).pop();
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _openAttachmentTray() async {
    final pal = MozaicPalette.of(context);
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        decoration: BoxDecoration(
          color: pal.surfaceElevated,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border(top: BorderSide(color: pal.borderStrong, width: 1.4)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: pal.borderStrong, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 14),
            Text('Drop Into Chat', style: MozaicTheme.display(19, context: context)),
            const SizedBox(height: 14),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 2.35,
              children: [
                _AttachActionTile(
                  icon: Icons.album_rounded,
                  label: 'Spotify Track',
                  color: MozaicColors.mint,
                  onTap: () async {
                    Navigator.of(context).pop();
                    final track = await showTrackPickerSheet(context);
                    if (track != null && mounted) {
                      store.sendRichMessage(toId: widget.otherId, kind: 'song', track: track);
                    }
                  },
                ),
                _AttachActionTile(
                  icon: Icons.add_photo_alternate_rounded,
                  label: 'Upload Photo',
                  color: MozaicColors.iceCyan,
                  onTap: () async {
                    Navigator.of(context).pop();
                    final id = await pickUserPhotoAsMediaId();
                    if (id != null && mounted) {
                      store.sendRichMessage(toId: widget.otherId, kind: 'photo', mediaRef: id);
                    }
                  },
                ),
                _AttachActionTile(
                  icon: Icons.auto_awesome_rounded,
                  label: 'Y2K Sticker',
                  color: MozaicColors.orchid,
                  onTap: () {
                    Navigator.of(context).pop();
                    _openStickerPicker();
                  },
                ),
                _AttachActionTile(
                  icon: Icons.photo_library_rounded,
                  label: 'Y2K Gallery',
                  color: MozaicColors.lavender,
                  onTap: () {
                    Navigator.of(context).pop();
                    _openGalleryPhotoPicker();
                  },
                ),
                _AttachActionTile(
                  icon: Icons.style_rounded,
                  label: 'Mozaic Card',
                  color: MozaicColors.cream,
                  onTap: () {
                    Navigator.of(context).pop();
                    final me = store.me!;
                    store.sendRichMessage(
                      toId: widget.otherId,
                      kind: 'card_share',
                      body: '${me.name} · ${me.typeName}',
                    );
                  },
                ),
                _AttachActionTile(
                  icon: Icons.vibration_rounded,
                  label: 'Vibe Ping!',
                  color: const Color(0xFFFF75B5),
                  onTap: () {
                    Navigator.of(context).pop();
                    _sendNudge();
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openStickerPicker() async {
    final pal = MozaicPalette.of(context);
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        decoration: BoxDecoration(
          color: pal.surfaceElevated,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border(top: BorderSide(color: pal.borderStrong, width: 1.4)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Send Y2K Sticker', style: MozaicTheme.display(18, context: context)),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final st in y2kStickers)
                  GestureDetector(
                    onTap: () {
                      store.sendRichMessage(toId: widget.otherId, kind: 'sticker', mediaRef: st.id);
                      Navigator.of(context).pop();
                    },
                    child: Y2kStickerBadge(stickerId: st.id),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openGalleryPhotoPicker() async {
    final pal = MozaicPalette.of(context);
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        height: 360,
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        decoration: BoxDecoration(
          color: pal.surfaceElevated,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border(top: BorderSide(color: pal.borderStrong, width: 1.4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Send Y2K Visual', style: MozaicTheme.display(18, context: context)),
            const SizedBox(height: 12),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: galleryMediaItems.length,
                itemBuilder: (_, i) {
                  final item = galleryMediaItems[i];
                  return GestureDetector(
                    onTap: () {
                      store.sendRichMessage(toId: widget.otherId, kind: 'photo', mediaRef: item.id);
                      Navigator.of(context).pop();
                    },
                    child: Y2kVisualFrame(mediaId: item.id, borderRadius: 12),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showMessageActions(Message msg) async {
    final pal = MozaicPalette.of(context);
    const emojis = ['❤️', '🔥', '✨', '💿', '😭', '👀'];
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
        decoration: BoxDecoration(
          color: pal.surfaceElevated,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
          border: Border(top: BorderSide(color: pal.borderStrong, width: 1.4)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (final e in emojis)
                  GestureDetector(
                    onTap: () {
                      store.toggleMessageReaction(msg.id, e);
                      Navigator.of(context).pop();
                    },
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: msg.reactions[store.me?.id] == e
                            ? pal.accent.withValues(alpha: 0.25)
                            : (pal.isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.05)),
                      ),
                      child: Text(e, style: const TextStyle(fontSize: 22)),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            ListTile(
              leading: Icon(Icons.reply_rounded, color: pal.text),
              title: Text('Reply to message', style: TextStyle(fontWeight: FontWeight.w700, color: pal.text)),
              onTap: () {
                Navigator.of(context).pop();
                setState(() => _replyingTo = msg);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final other = store.profileById(widget.otherId);
    if (other == null) {
      return const Scaffold(body: Center(child: Text('Chat unavailable')));
    }

    final pal = MozaicPalette.of(context);
    final theme = chatThemeById(store.chatThemeFor(other.id));
    final msgs = store.messagesWith(other.id);
    final isTyping = store.isTyping(other.id);

    return Scaffold(
      backgroundColor: pal.canvas,
      body: AnimatedBuilder(
        animation: _shakeCtrl,
        builder: (_, child) {
          final dx = math.sin(_shakeCtrl.value * math.pi * 6) * (1 - _shakeCtrl.value) * 12;
          return Transform.translate(offset: Offset(dx, 0), child: child);
        },
        child: AuroraBackground(
          glows: theme.glows,
          pattern: 'stars',
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: Column(
                  children: [
                    // Chat Header Bar
                    Container(
                      padding: const EdgeInsets.fromLTRB(6, 8, 10, 10),
                      decoration: BoxDecoration(
                        border: Border(bottom: BorderSide(color: pal.border)),
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: Icon(Icons.arrow_back_ios_new_rounded, size: 19, color: pal.text),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ProfileScreen(profileId: other.id),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Avatar(
                                    name: other.name,
                                    typeName: other.typeName,
                                    mediaId: other.avatarMediaId,
                                    size: 40,
                                    accentColor: other.style.accent,
                                    shape: other.style.avatarShape,
                                    showOnline: other.isOnline,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          other.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5, color: pal.text),
                                        ),
                                        Text(
                                          isTyping
                                              ? 'typing...'
                                              : (other.isOnline
                                                  ? (other.statusLine.isNotEmpty ? other.statusLine : 'Active now')
                                                  : other.typeName),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: isTyping ? theme.accent : pal.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Send MSN Vibe Ping',
                            onPressed: _sendNudge,
                            icon: Icon(Icons.vibration_rounded, color: theme.accent),
                          ),
                          IconButton(
                            tooltip: 'Chat Theme',
                            onPressed: _openThemePicker,
                            icon: Icon(Icons.palette_outlined, color: pal.text),
                          ),
                        ],
                      ),
                    ),

                    // Message List
                    Expanded(
                      child: ListView.builder(
                        controller: _scroll,
                        padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                        itemCount: msgs.length + (isTyping ? 1 : 0),
                        itemBuilder: (_, i) {
                          if (i == msgs.length) {
                            return _TypingBubble(other: other, theme: theme);
                          }
                          final msg = msgs[i];
                          final isMe = msg.fromId == store.me?.id;
                          return _MessageBubble(
                            message: msg,
                            isMe: isMe,
                            theme: theme,
                            otherName: other.name,
                            onLongPress: () => _showMessageActions(msg),
                            onDoubleTap: () => store.toggleMessageReaction(msg.id, '❤️'),
                          );
                        },
                      ),
                    ),

                    // Reply Preview Banner
                    if (_replyingTo != null)
                      Container(
                        padding: const EdgeInsets.fromLTRB(16, 8, 10, 8),
                        decoration: BoxDecoration(
                          color: pal.surfaceElevated,
                          border: Border(top: BorderSide(color: pal.border)),
                        ),
                        child: Row(
                          children: [
                            Container(width: 3, height: 28, color: theme.accent),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Replying to ${_replyingTo!.fromId == store.me?.id ? 'yourself' : other.name}',
                                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: theme.accent),
                                  ),
                                  Text(
                                    _replyingTo!.inboxPreview,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: 12.5, color: pal.textMuted),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              iconSize: 18,
                              onPressed: () => setState(() => _replyingTo = null),
                              icon: Icon(Icons.close_rounded, color: pal.textMuted),
                            ),
                          ],
                        ),
                      ),

                    // Composer Bar
                    Container(
                      padding: const EdgeInsets.fromLTRB(10, 8, 10, 12),
                      decoration: BoxDecoration(
                        color: pal.navBg,
                        border: Border(top: BorderSide(color: pal.border)),
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: _openAttachmentTray,
                            tooltip: 'Attach Track, Photo, Sticker, or Card',
                            style: IconButton.styleFrom(
                              backgroundColor: theme.accent.withValues(alpha: 0.18),
                              foregroundColor: MozaicColors.readableAccent(theme.accent, isDark: pal.isDark),
                            ),
                            icon: const Icon(Icons.add_rounded),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _recordingVoice
                                ? Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(20),
                                      color: const Color(0xFFFF4D7E).withValues(alpha: 0.18),
                                      border: Border.all(color: const Color(0xFFFF4D7E)),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.fiber_manual_record_rounded, size: 14, color: Color(0xFFFF4D7E)),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Recording voice note · 0:${_recordSeconds.toString().padLeft(2, '0')}',
                                          style: ProfileFonts.mono(12, color: pal.text, weight: FontWeight.w700),
                                        ),
                                      ],
                                    ),
                                  )
                                : TextField(
                                    controller: _input,
                                    textInputAction: TextInputAction.send,
                                    onChanged: (_) => setState(() {}),
                                    onSubmitted: (_) => _sendText(),
                                    decoration: mozaicField(context, 'Message ${other.name}...'),
                                  ),
                          ),
                          const SizedBox(width: 8),
                          if (_input.text.trim().isEmpty)
                            IconButton.filled(
                              style: IconButton.styleFrom(
                                backgroundColor: _recordingVoice
                                    ? const Color(0xFFFF4D7E)
                                    : theme.accent.withValues(alpha: 0.22),
                                foregroundColor: _recordingVoice
                                    ? Colors.white
                                    : MozaicColors.readableAccent(theme.accent, isDark: pal.isDark),
                              ),
                              tooltip: _recordingVoice ? 'Send Voice Note' : 'Record Voice Note',
                              onPressed: _toggleVoiceRecord,
                              icon: Icon(_recordingVoice ? Icons.send_rounded : Icons.mic_rounded),
                            )
                          else
                            IconButton.filled(
                              style: IconButton.styleFrom(
                                backgroundColor: theme.accent,
                                foregroundColor: MozaicColors.contrastOn(theme.accent),
                              ),
                              onPressed: _sendText,
                              icon: const Icon(Icons.arrow_upward_rounded),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.message,
    required this.isMe,
    required this.theme,
    required this.otherName,
    required this.onLongPress,
    required this.onDoubleTap,
  });

  final Message message;
  final bool isMe;
  final ChatThemeConfig theme;
  final String otherName;
  final VoidCallback onLongPress;
  final VoidCallback onDoubleTap;

  @override
  Widget build(BuildContext context) {
    final pal = MozaicPalette.of(context);

    // Special centered MSN Vibe Ping banner
    if (message.kind == 'nudge') {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                colors: [
                  theme.accent.withValues(alpha: 0.24),
                  theme.bubbleGradient.last.withValues(alpha: 0.16),
                ],
              ),
              border: Border.all(color: theme.accent.withValues(alpha: 0.6)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.vibration_rounded, size: 15, color: MozaicColors.readableAccent(theme.accent, isDark: pal.isDark)),
                const SizedBox(width: 6),
                Text(
                  '${isMe ? 'You' : otherName} sent a Vibe Ping!',
                  style: ProfileFonts.mono(11.5, color: pal.text, weight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final fgOnMine = MozaicColors.contrastOn(theme.bubbleGradient.first);

    Widget content;
    if (message.kind == 'song' && message.track != null) {
      content = SizedBox(
        width: 260,
        child: MusicPlayerCard(track: message.track!, compact: true, accentOverride: theme.accent),
      );
    } else if (message.kind == 'photo' && message.mediaRef.isNotEmpty) {
      content = SizedBox(
        width: 220,
        child: Y2kVisualFrame(mediaId: message.mediaRef, height: 180, borderRadius: 16),
      );
    } else if (message.kind == 'sticker' && message.mediaRef.isNotEmpty) {
      content = Y2kStickerBadge(stickerId: message.mediaRef);
    } else if (message.kind == 'voice') {
      content = _VoiceNoteBubble(seconds: message.voiceSeconds, isMe: isMe, accent: theme.accent);
    } else {
      content = Container(
        constraints: const BoxConstraints(maxWidth: 280),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          gradient: isMe ? LinearGradient(colors: theme.bubbleGradient) : null,
          color: isMe
              ? null
              : (pal.isDark
                  ? Colors.white.withValues(alpha: 0.10)
                  : Colors.white.withValues(alpha: 0.92)),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isMe ? 18 : 4),
            bottomRight: Radius.circular(isMe ? 4 : 18),
          ),
          border: isMe ? null : Border.all(color: pal.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (message.replyPreview.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: isMe ? 0.16 : 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  message.replyPreview,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: (isMe ? fgOnMine : pal.textMuted).withValues(alpha: 0.85),
                  ),
                ),
              ),
            if (message.kind == 'card_share')
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.style_rounded, size: 16, color: isMe ? fgOnMine : theme.accent),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'Mozaic Card · ${message.body}',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: isMe ? fgOnMine : pal.text,
                      ),
                    ),
                  ),
                ],
              )
            else
              Text(
                message.body,
                style: TextStyle(
                  fontSize: 14.5,
                  height: 1.38,
                  color: isMe ? fgOnMine : pal.text,
                ),
              ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Align(
        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: GestureDetector(
          onLongPress: onLongPress,
          onDoubleTap: onDoubleTap,
          child: Column(
            crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              content,
              if (message.reactions.isNotEmpty)
                Transform.translate(
                  offset: const Offset(0, -6),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: pal.surfaceElevated,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: pal.borderStrong),
                    ),
                    child: Text(
                      message.reactions.values.join(' '),
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(top: 2, left: 4, right: 4),
                child: Text(
                  timeAgo(message.createdAt),
                  style: ProfileFonts.mono(9.5, color: pal.textSubtle),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VoiceNoteBubble extends StatefulWidget {
  const _VoiceNoteBubble({required this.seconds, required this.isMe, required this.accent});

  final int seconds;
  final bool isMe;
  final Color accent;

  @override
  State<_VoiceNoteBubble> createState() => _VoiceNoteBubbleState();
}

class _VoiceNoteBubbleState extends State<_VoiceNoteBubble> {
  bool _playing = false;
  double _progress = 0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _toggle() {
    setState(() => _playing = !_playing);
    if (_playing) {
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(milliseconds: 120), (_) {
        if (!mounted) return;
        setState(() {
          _progress += 0.04;
          if (_progress >= 1.0) {
            _progress = 0;
            _playing = false;
            _timer?.cancel();
          }
        });
      });
    } else {
      _timer?.cancel();
    }
  }

  @override
  Widget build(BuildContext context) {
    final pal = MozaicPalette.of(context);
    const bars = [0.35, 0.7, 0.5, 0.95, 0.6, 0.85, 0.4, 0.75, 0.9, 0.45, 0.65, 0.35];

    return Container(
      width: 224,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: widget.isMe
            ? widget.accent.withValues(alpha: pal.isDark ? 0.28 : 0.22)
            : (pal.isDark ? Colors.white10 : Colors.white.withValues(alpha: 0.92)),
        border: Border.all(color: widget.accent.withValues(alpha: 0.55)),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: _toggle,
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(shape: BoxShape.circle, color: widget.accent),
              child: Icon(
                _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                size: 20,
                color: MozaicColors.contrastOn(widget.accent),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (var i = 0; i < bars.length; i++)
                  Container(
                    width: 3.2,
                    height: 24 * bars[i],
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      color: (i / bars.length) <= _progress
                          ? MozaicColors.readableAccent(widget.accent, isDark: pal.isDark)
                          : pal.textSubtle,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '0:${widget.seconds.toString().padLeft(2, '0')}',
            style: ProfileFonts.mono(11, color: pal.textMuted, weight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble({required this.other, required this.theme});

  final Profile other;
  final ChatThemeConfig theme;

  @override
  Widget build(BuildContext context) {
    final pal = MozaicPalette.of(context);
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: pal.isDark ? Colors.white10 : Colors.white.withValues(alpha: 0.9),
          border: Border.all(color: pal.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${other.name} is typing',
              style: ProfileFonts.mono(11.5, color: MozaicColors.readableAccent(theme.accent, isDark: pal.isDark)),
            ),
            const SizedBox(width: 6),
            SizedBox(
              width: 12,
              height: 12,
              child: CircularProgressIndicator(strokeWidth: 2, color: theme.accent),
            ),
          ],
        ),
      ),
    );
  }
}

class _AttachActionTile extends StatelessWidget {
  const _AttachActionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pal = MozaicPalette.of(context);
    return Material(
      color: color.withValues(alpha: pal.isDark ? 0.16 : 0.14),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: 0.45)),
          ),
          child: Row(
            children: [
              Icon(icon, color: MozaicColors.readableAccent(color, isDark: pal.isDark), size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: pal.text),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
