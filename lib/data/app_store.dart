import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../quiz/personality.dart';
import 'media_gallery.dart';
import 'models.dart';
import 'music_catalog.dart';
import 'seed.dart';

const _storageKey = 'mozaic_state_v2';

/// Central reactive store for Mozaic (theme mode, accounts, customizable MySpace
/// profiles, Instagram-style visual feed, Vibe Match connections, and rich DMs).
/// Persisted locally in SharedPreferences so everything survives refreshes.
class AppStore extends ChangeNotifier {
  final List<Profile> _profiles = [];
  final List<Account> _accounts = [];
  final List<Post> _posts = [];
  final List<Connection> _connections = [];
  final List<Message> _messages = [];
  final Map<String, String> _chatThemes = {};
  final Set<String> _typingIds = {};

  String? _currentId;
  bool _isDarkMode = true;
  SharedPreferences? _prefs;
  final Random _rng = Random();

  // ---------- Theme Mode (Dark / Light) ----------

  bool get isDarkMode => _isDarkMode;

  void toggleThemeMode() {
    _isDarkMode = !_isDarkMode;
    _changed();
  }

  void setDarkMode(bool dark) {
    if (_isDarkMode == dark) return;
    _isDarkMode = dark;
    _changed();
  }

  // ---------- Start-up & Persistence ----------

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    final raw = _prefs!.getString(_storageKey);
    if (raw != null) {
      try {
        _load(jsonDecode(raw) as Map<String, dynamic>);
        return;
      } catch (_) {
        // Saved data invalid or outdated schema: reload fresh seed.
      }
    }
    _loadSeed();
    _save();
  }

  void _loadSeed() {
    final seed = buildSeed();
    _profiles
      ..clear()
      ..addAll(seed.profiles);
    _accounts.clear();
    _posts
      ..clear()
      ..addAll(seed.posts);
    _connections
      ..clear()
      ..addAll(seed.connections);
    _messages
      ..clear()
      ..addAll(seed.messages);
    _chatThemes
      ..clear()
      ..addAll(seed.chatThemes);
    _typingIds.clear();
    _currentId = null;
  }

  void _load(Map<String, dynamic> j) {
    List<T> list<T>(String key, T Function(Map<String, dynamic>) f) =>
        ((j[key] as List?) ?? []).map((e) => f(e as Map<String, dynamic>)).toList();

    _profiles
      ..clear()
      ..addAll(list('profiles', Profile.fromJson));
    _accounts
      ..clear()
      ..addAll(list('accounts', Account.fromJson));
    _posts
      ..clear()
      ..addAll(list('posts', Post.fromJson));
    _connections
      ..clear()
      ..addAll(list('connections', Connection.fromJson));
    _messages
      ..clear()
      ..addAll(list('messages', Message.fromJson));

    _chatThemes.clear();
    final rawThemes = (j['chatThemes'] as Map?) ?? {};
    for (final e in rawThemes.entries) {
      _chatThemes[e.key.toString()] = e.value.toString();
    }

    _currentId = j['currentId'] as String?;
    _isDarkMode = (j['isDarkMode'] as bool?) ?? true;
    if (_profiles.isEmpty) throw const FormatException('empty');
  }

  void _save() {
    final data = {
      'profiles': _profiles.map((p) => p.toJson()).toList(),
      'accounts': _accounts.map((a) => a.toJson()).toList(),
      'posts': _posts.map((p) => p.toJson()).toList(),
      'connections': _connections.map((c) => c.toJson()).toList(),
      'messages': _messages.map((m) => m.toJson()).toList(),
      'chatThemes': _chatThemes,
      'currentId': _currentId,
      'isDarkMode': _isDarkMode,
    };
    _prefs?.setString(_storageKey, jsonEncode(data));
  }

  void _changed() {
    _save();
    notifyListeners();
  }

  String _newId() => '${DateTime.now().microsecondsSinceEpoch}${_rng.nextInt(9999)}';
  int _now() => DateTime.now().millisecondsSinceEpoch;

  void resetDemoData() {
    _loadSeed();
    _changed();
  }

  // ---------- Accounts ----------

  bool get loggedIn => me != null;

  Profile? get me => _currentId == null ? null : profileById(_currentId!);

  Profile? profileById(String id) {
    for (final p in _profiles) {
      if (p.id == id) return p;
    }
    return null;
  }

  List<Profile> get allProfiles => List.unmodifiable(_profiles);

  List<Profile> get others => _profiles.where((p) => p.id != _currentId).toList();

  bool isUsernameAvailable(String name) =>
      !_profiles.any((p) => p.username.toLowerCase() == name.toLowerCase());

  String _hash(String email, String password) =>
      sha256.convert(utf8.encode('${email.toLowerCase()}|$password')).toString();

  String? signUp({
    required String email,
    required String password,
    required String username,
    required int birthYear,
    required Map<Trait, int> scores,
  }) {
    final e = email.trim().toLowerCase();
    if (_accounts.any((a) => a.email == e)) {
      return 'There is already an account with this email.';
    }
    if (!isUsernameAvailable(username)) return 'That username is taken. Try another one.';

    final ranked = rankTraits(scores);
    final type = typeFor(ranked[0], ranked[1]);
    final profile = Profile(
      id: _newId(),
      username: username,
      scores: Map<Trait, int>.of(scores),
      typeName: type.name,
      birthYear: birthYear,
      anthem: musicCatalog.first,
      isOnline: true,
    );
    _profiles.add(profile);
    _accounts.add(Account(email: e, passwordHash: _hash(e, password), profileId: profile.id));
    _currentId = profile.id;
    _changed();
    return null;
  }

  String? logIn(String email, String password) {
    final e = email.trim().toLowerCase();
    for (final a in _accounts) {
      if (a.email == e && a.passwordHash == _hash(e, password)) {
        _currentId = a.profileId;
        _changed();
        return null;
      }
    }
    return 'Wrong email or password.';
  }

  void enterDemo() {
    _currentId = 'demo';
    _changed();
  }

  void logOut() {
    _currentId = null;
    _changed();
  }

  // ---------- Full Profile & MySpace Studio Customization ----------

  void updateDetails({
    required String displayName,
    String? pronouns,
    required String city,
    required String bio,
    String? statusLine,
    String? badge,
    String? avatarMediaId,
    required List<String> interests,
  }) {
    final p = me;
    if (p == null) return;
    p.displayName = displayName.trim();
    if (pronouns != null) p.pronouns = pronouns.trim();
    p.city = city.trim();
    p.bio = bio.trim();
    if (statusLine != null) p.statusLine = statusLine.trim();
    if (badge != null) p.badge = badge.trim();
    if (avatarMediaId != null) p.avatarMediaId = avatarMediaId;
    p.interests = interests;
    _changed();
  }

  void saveFullProfileCustomization({
    required ProfileStyle style,
    required List<ProfileBlock> blocks,
    List<MusicTrack>? playlist,
    String? playlistTitle,
    MusicTrack? anthem,
    bool clearAnthem = false,
    String? avatarMediaId,
    required List<String> topFriends,
    String? statusLine,
  }) {
    final p = me;
    if (p == null) return;
    p.style = style.copy();
    p.customBlocks = blocks.map((b) => b.copy()).toList();
    if (playlist != null) {
      p.playlist = List<MusicTrack>.of(playlist);
    } else if (clearAnthem) {
      p.playlist = [];
    } else if (anthem != null) {
      p.playlist = [anthem];
    }
    if (playlistTitle != null) {
      p.playlistTitle = playlistTitle.trim().isEmpty ? 'My Rotation' : playlistTitle.trim();
    }
    if (avatarMediaId != null) {
      p.avatarMediaId = avatarMediaId;
    }
    p.topFriends = List<String>.of(topFriends);
    if (statusLine != null) p.statusLine = statusLine.trim();
    _changed();
  }

  void updateAvatar(String mediaId) {
    final p = me;
    if (p == null) return;
    p.avatarMediaId = mediaId;
    _changed();
  }

  void updateVibeNote(String text, {String mood = '✦', String trackId = ''}) {
    final p = me;
    if (p == null) return;
    final clean = text.trim();
    if (clean.isEmpty) {
      p.vibeNote = null;
    } else {
      p.vibeNote = VibeNote(
        text: clean,
        mood: mood,
        trackId: trackId,
        updatedAt: _now(),
      );
    }
    _changed();
  }

  void addGuestbookEntry(String targetProfileId, String body, {String stickerId = ''}) {
    final p = me;
    final target = profileById(targetProfileId);
    final text = body.trim();
    if (p == null || target == null || text.isEmpty) return;
    target.guestbook.insert(
      0,
      GuestbookEntry(
        id: _newId(),
        authorId: p.id,
        body: text,
        stickerId: stickerId,
        createdAt: _now(),
      ),
    );
    _changed();
  }

  void voteProfilePoll(String targetProfileId, String blockId, int optionIndex) {
    final p = me;
    final target = profileById(targetProfileId);
    if (p == null || target == null) return;
    for (final b in target.customBlocks) {
      if (b.id == blockId && b.type == 'poll') {
        final votes = Map<String, dynamic>.from((b.data['votes'] as Map?) ?? {});
        votes[p.id] = optionIndex;
        b.data['votes'] = votes;
        _changed();
        return;
      }
    }
  }

  // ---------- Feed Posts (Instagram x MySpace, Zero Reels) ----------

  List<Post> get feed {
    final list = List<Post>.of(_posts);
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  List<Post> get followingFeed {
    final ids = <String>{if (_currentId != null) _currentId!};
    for (final p in connectedPeople) {
      ids.add(p.id);
    }
    if (me != null) ids.addAll(me!.topFriends);
    return feed.where((post) => ids.contains(post.authorId)).toList();
  }

  List<Post> get savedFeed {
    final my = _currentId;
    if (my == null) return [];
    return feed.where((post) => post.savedBy.contains(my)).toList();
  }

  List<Post> postsBy(String authorId) => feed.where((p) => p.authorId == authorId).toList();

  Post? postById(String id) {
    for (final p in _posts) {
      if (p.id == id) return p;
    }
    return null;
  }

  void addRichPost({
    required String body,
    String kind = 'bulletin',
    List<String> mediaIds = const [],
    MusicTrack? track,
    String location = '',
    String moodTag = '',
    String pollQuestion = '',
    List<String> pollOptions = const [],
  }) {
    final p = me;
    if (p == null) return;
    final text = body.trim();
    if (text.isEmpty && mediaIds.isEmpty && track == null && pollQuestion.trim().isEmpty) return;

    _posts.add(Post(
      id: _newId(),
      authorId: p.id,
      body: text,
      createdAt: _now(),
      kind: kind,
      mediaIds: List<String>.of(mediaIds),
      track: track,
      location: location.trim(),
      moodTag: moodTag.trim(),
      pollQuestion: pollQuestion.trim(),
      pollOptions: pollOptions.where((e) => e.trim().isNotEmpty).map((e) => e.trim()).toList(),
    ));
    _changed();
  }

  void toggleLike(String postId) {
    final p = me;
    final post = postById(postId);
    if (p == null || post == null) return;
    if (!post.likedBy.remove(p.id)) post.likedBy.add(p.id);
    _changed();
  }

  void ensureLiked(String postId) {
    final p = me;
    final post = postById(postId);
    if (p == null || post == null) return;
    if (post.likedBy.add(p.id)) _changed();
  }

  void toggleSave(String postId) {
    final p = me;
    final post = postById(postId);
    if (p == null || post == null) return;
    if (!post.savedBy.remove(p.id)) post.savedBy.add(p.id);
    _changed();
  }

  void votePostPoll(String postId, int optionIndex) {
    final p = me;
    final post = postById(postId);
    if (p == null || post == null) return;
    post.pollVotes[p.id] = optionIndex;
    _changed();
  }

  void addComment(String postId, String body) {
    final p = me;
    final post = postById(postId);
    final text = body.trim();
    if (p == null || post == null || text.isEmpty) return;
    post.comments.add(Comment(id: _newId(), authorId: p.id, body: text, createdAt: _now()));
    _changed();
  }

  // ---------- Connections ----------

  /// 'none', 'requested' or 'connected'
  String connectionStatus(String otherId) {
    final my = _currentId;
    for (final c in _connections) {
      if ((c.a == my && c.b == otherId) || (c.a == otherId && c.b == my)) return c.status;
    }
    return 'none';
  }

  bool hasIncomingRequestFrom(String otherId) {
    return _connections.any((c) => c.a == otherId && c.b == _currentId && c.status == 'requested');
  }

  List<Profile> get incomingRequests {
    final result = <Profile>[];
    for (final c in _connections) {
      if (c.b == _currentId && c.status == 'requested') {
        final p = profileById(c.a);
        if (p != null) result.add(p);
      }
    }
    return result;
  }

  void sendRequest(String otherId) {
    final my = _currentId;
    if (my == null || connectionStatus(otherId) != 'none') return;
    _connections.add(Connection(a: my, b: otherId, status: 'requested'));
    _changed();

    final other = profileById(otherId);
    if (other != null && other.isSeed) {
      Timer(const Duration(seconds: 2), () {
        final c = _findConnection(my, otherId);
        final user = profileById(my);
        if (c == null || user == null || c.status != 'requested') return;
        c.status = 'connected';
        _messages.add(Message(
          id: _newId(),
          fromId: otherId,
          toId: my,
          body: 'Hey! Just checked out your ${user.typeName} space — obsessed with the vibe.',
          createdAt: _now(),
        ));
        _changed();
      });
    }
  }

  Connection? _findConnection(String x, String y) {
    for (final c in _connections) {
      if ((c.a == x && c.b == y) || (c.a == y && c.b == x)) return c;
    }
    return null;
  }

  void acceptRequest(String fromId) {
    final c = _findConnection(fromId, _currentId ?? '');
    if (c == null) return;
    c.status = 'connected';
    _changed();
  }

  void declineRequest(String fromId) {
    _connections.removeWhere((c) => c.a == fromId && c.b == _currentId);
    _changed();
  }

  // ---------- Rich Messaging ----------

  String chatThemeFor(String otherId) => _chatThemes[otherId] ?? 'chrome';

  void setChatTheme(String otherId, String themeId) {
    _chatThemes[otherId] = themeId;
    _changed();
  }

  bool isTyping(String profileId) => _typingIds.contains(profileId);

  List<Profile> get connectedPeople {
    final result = <Profile>[];
    for (final c in _connections) {
      if (c.status != 'connected') continue;
      String? other;
      if (c.a == _currentId) other = c.b;
      if (c.b == _currentId) other = c.a;
      if (other == null) continue;
      final p = profileById(other);
      if (p != null) result.add(p);
    }
    result.sort((x, y) {
      final lx = lastMessageWith(x.id)?.createdAt ?? 0;
      final ly = lastMessageWith(y.id)?.createdAt ?? 0;
      return ly.compareTo(lx);
    });
    return result;
  }

  List<Message> messagesWith(String otherId) {
    final my = _currentId;
    final list = _messages
        .where((m) => (m.fromId == my && m.toId == otherId) || (m.fromId == otherId && m.toId == my))
        .toList();
    list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return list;
  }

  Message? lastMessageWith(String otherId) {
    final list = messagesWith(otherId);
    return list.isEmpty ? null : list.last;
  }

  int unreadFrom(String otherId) =>
      _messages.where((m) => m.fromId == otherId && m.toId == _currentId && !m.read).length;

  int get unreadCount => _messages.where((m) => m.toId == _currentId && !m.read).length;

  void markRead(String otherId) {
    var changed = false;
    for (final m in _messages) {
      if (m.fromId == otherId && m.toId == _currentId && !m.read) {
        m.read = true;
        changed = true;
      }
    }
    if (changed) _changed();
  }

  void toggleMessageReaction(String messageId, String emoji) {
    final my = _currentId;
    if (my == null) return;
    for (final m in _messages) {
      if (m.id == messageId) {
        if (m.reactions[my] == emoji) {
          m.reactions.remove(my);
        } else {
          m.reactions[my] = emoji;
        }
        _changed();
        return;
      }
    }
  }

  void sendRichMessage({
    required String toId,
    String body = '',
    String kind = 'text',
    String mediaRef = '',
    MusicTrack? track,
    int voiceSeconds = 0,
    String replyToId = '',
    String replyPreview = '',
  }) {
    final my = _currentId;
    final text = body.trim();
    if (my == null) return;
    if (kind == 'text' && text.isEmpty) return;

    // Ensure connection exists if replying from Vibe Note or sharing a post
    if (connectionStatus(toId) == 'none') {
      _connections.add(Connection(a: my, b: toId, status: 'connected'));
    }

    final sent = Message(
      id: _newId(),
      fromId: my,
      toId: toId,
      body: text,
      createdAt: _now(),
      kind: kind,
      mediaRef: mediaRef,
      track: track,
      voiceSeconds: voiceSeconds,
      replyToId: replyToId,
      replyPreview: replyPreview,
      read: true,
    );
    _messages.add(sent);
    _changed();

    final other = profileById(toId);
    if (other != null && other.isSeed) {
      // Trigger realistic typing indicator, then context-aware reply
      Timer(const Duration(milliseconds: 500), () {
        _typingIds.add(toId);
        notifyListeners();
      });

      Timer(Duration(milliseconds: 1800 + _rng.nextInt(1200)), () {
        _typingIds.remove(toId);
        final user = profileById(my);
        if (user == null) {
          notifyListeners();
          return;
        }

        // Occasionally react to the user's message too
        if (kind == 'song') {
          sent.reactions[toId] = '💿';
        } else if (kind == 'photo') {
          sent.reactions[toId] = '🔥';
        } else if (_rng.nextBool()) {
          sent.reactions[toId] = const ['❤️', '✨', '👀'][_rng.nextInt(3)];
        }

        _messages.add(_buildSmartReply(other, user, sent));
        _changed();
      });
    }
  }

  Message _buildSmartReply(Profile bot, Profile user, Message incoming) {
    if (incoming.kind == 'nudge') {
      return Message(
        id: _newId(),
        fromId: bot.id,
        toId: user.id,
        body: 'WHOA okay I felt my whole screen shake!! What\'s up?',
        createdAt: _now(),
      );
    }
    if (incoming.kind == 'song' && incoming.track != null) {
      return Message(
        id: _newId(),
        fromId: bot.id,
        toId: user.id,
        body: '"${incoming.track!.title}" by ${incoming.track!.artist}?! Instant add to my rotation. Listen to this back:',
        createdAt: _now(),
      );
    }
    if (incoming.kind == 'voice') {
      return Message(
        id: _newId(),
        fromId: bot.id,
        toId: user.id,
        body: 'Just played your voice note twice haha — totally agree, let\'s do it.',
        createdAt: _now(),
      );
    }
    if (incoming.kind == 'photo') {
      return Message(
        id: _newId(),
        fromId: bot.id,
        toId: user.id,
        body: 'Wait the lighting in that shot is unreal. Put that in your scrapbook!',
        createdAt: _now(),
      );
    }
    if (incoming.kind == 'sticker') {
      final st = stickerById(incoming.mediaRef);
      return Message(
        id: _newId(),
        fromId: bot.id,
        toId: user.id,
        body: '${st.label} energy received ✨',
        createdAt: _now(),
      );
    }
    if (incoming.kind == 'post_share') {
      return Message(
        id: _newId(),
        fromId: bot.id,
        toId: user.id,
        body: 'Haha I saw this on the feed earlier and immediately saved it!',
        createdAt: _now(),
      );
    }

    final mine = user.interests.map((e) => e.toLowerCase()).toSet();
    final shared = bot.interests.where((i) => mine.contains(i.toLowerCase())).toList();
    final topic = shared.isNotEmpty
        ? shared.first
        : (bot.interests.isNotEmpty ? bot.interests.first : 'music');
    final options = [
      'Honestly that is peak ${user.typeName} behavior. Tell me more!',
      'Wait I was literally just thinking about ${topic.toLowerCase()} today.',
      'Hold on, did you customize your profile anthem yet? I need new song recs.',
      'YES! We need a proper hangout this weekend, I\'ll bring my digicam.',
      'Haha no way — drop a track in here so I can hear the vibe!',
    ];
    return Message(
      id: _newId(),
      fromId: bot.id,
      toId: user.id,
      body: options[_rng.nextInt(options.length)],
      createdAt: _now(),
    );
  }
}

final AppStore store = AppStore();
