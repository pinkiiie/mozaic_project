import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../quiz/personality.dart';
import 'models.dart';
import 'seed.dart';

const _storageKey = 'mozaic_state_v1';

/// The one place where all app data lives (accounts, profiles, posts,
/// connections, messages). Data is saved in the browser, so it survives a refresh.
/// Later this file can be swapped for a real backend (for example Supabase)
/// without changing the screens.
class AppStore extends ChangeNotifier {
  final List<Profile> _profiles = [];
  final List<Account> _accounts = [];
  final List<Post> _posts = [];
  final List<Connection> _connections = [];
  final List<Message> _messages = [];
  String? _currentId;
  SharedPreferences? _prefs;
  final Random _rng = Random();

  // ---------- start-up and saving ----------

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    final raw = _prefs!.getString(_storageKey);
    if (raw != null) {
      try {
        _load(jsonDecode(raw) as Map<String, dynamic>);
        return;
      } catch (_) {
        // Saved data is broken: start again with the demo data.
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
    _currentId = j['currentId'] as String?;
    if (_profiles.isEmpty) throw const FormatException('empty');
  }

  void _save() {
    final data = {
      'profiles': _profiles.map((p) => p.toJson()).toList(),
      'accounts': _accounts.map((a) => a.toJson()).toList(),
      'posts': _posts.map((p) => p.toJson()).toList(),
      'connections': _connections.map((c) => c.toJson()).toList(),
      'messages': _messages.map((m) => m.toJson()).toList(),
      'currentId': _currentId,
    };
    _prefs?.setString(_storageKey, jsonEncode(data));
  }

  void _changed() {
    _save();
    notifyListeners();
  }

  String _newId() => '${DateTime.now().microsecondsSinceEpoch}${_rng.nextInt(9999)}';
  int _now() => DateTime.now().millisecondsSinceEpoch;

  /// Brings back the original demo data (and logs out).
  void resetDemoData() {
    _loadSeed();
    _changed();
  }

  // ---------- accounts ----------

  bool get loggedIn => me != null;

  Profile? get me => _currentId == null ? null : profileById(_currentId!);

  Profile? profileById(String id) {
    for (final p in _profiles) {
      if (p.id == id) return p;
    }
    return null;
  }

  List<Profile> get others => _profiles.where((p) => p.id != _currentId).toList();

  bool isUsernameAvailable(String name) =>
      !_profiles.any((p) => p.username.toLowerCase() == name.toLowerCase());

  String _hash(String email, String password) =>
      sha256.convert(utf8.encode('${email.toLowerCase()}|$password')).toString();

  /// Returns an error message, or null when the account was created.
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
    );
    _profiles.add(profile);
    _accounts.add(Account(email: e, passwordHash: _hash(e, password), profileId: profile.id));
    _currentId = profile.id;
    _changed();
    return null;
  }

  /// Returns an error message, or null when the login worked.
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

  // ---------- profile ----------

  void updateDetails({
    required String displayName,
    required String city,
    required String bio,
    required List<String> interests,
  }) {
    final p = me;
    if (p == null) return;
    p.displayName = displayName.trim();
    p.city = city.trim();
    p.bio = bio.trim();
    p.interests = interests;
    _changed();
  }

  void updateCustomization({
    required String themeId,
    required List<String> blocks,
    required List<String> favorites,
    required String quote,
  }) {
    final p = me;
    if (p == null) return;
    p.themeId = themeId;
    p.blocks = blocks;
    p.favorites = favorites;
    p.quote = quote.trim();
    _changed();
  }

  // ---------- posts ----------

  List<Post> get feed {
    final list = List<Post>.of(_posts);
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  List<Post> postsBy(String authorId) => feed.where((p) => p.authorId == authorId).toList();

  Post? postById(String id) {
    for (final p in _posts) {
      if (p.id == id) return p;
    }
    return null;
  }

  void addPost(String body) {
    final p = me;
    final text = body.trim();
    if (p == null || text.isEmpty) return;
    _posts.add(Post(id: _newId(), authorId: p.id, body: text, createdAt: _now()));
    _changed();
  }

  void toggleLike(String postId) {
    final p = me;
    final post = postById(postId);
    if (p == null || post == null) return;
    if (!post.likedBy.remove(p.id)) post.likedBy.add(p.id);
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

  // ---------- connections ----------

  /// 'none', 'requested' or 'connected'
  String connectionStatus(String otherId) {
    final my = _currentId;
    for (final c in _connections) {
      if ((c.a == my && c.b == otherId) || (c.a == otherId && c.b == my)) return c.status;
    }
    return 'none';
  }

  bool hasIncomingRequestFrom(String otherId) {
    return _connections
        .any((c) => c.a == otherId && c.b == _currentId && c.status == 'requested');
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
      // Demo people accept after a moment and say hello.
      Timer(const Duration(seconds: 2), () {
        final c = _findConnection(my, otherId);
        final user = profileById(my);
        if (c == null || user == null || c.status != 'requested') return;
        c.status = 'connected';
        _messages.add(Message(
          id: _newId(),
          fromId: otherId,
          toId: my,
          body: 'Hey! Your ${user.typeName} mosaic caught my eye. Nice to meet you!',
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

  // ---------- messages ----------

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

  void sendMessage(String toId, String body) {
    final my = _currentId;
    final text = body.trim();
    if (my == null || text.isEmpty) return;
    _messages.add(Message(id: _newId(), fromId: my, toId: toId, body: text, createdAt: _now(), read: true));
    _changed();

    final other = profileById(toId);
    if (other != null && other.isSeed) {
      Timer(Duration(milliseconds: 1500 + _rng.nextInt(1500)), () {
        final user = profileById(my);
        if (user == null) return;
        _messages.add(Message(
          id: _newId(),
          fromId: toId,
          toId: my,
          body: _reply(other, user),
          createdAt: _now(),
        ));
        _changed();
      });
    }
  }

  String _reply(Profile bot, Profile user) {
    final mine = user.interests.map((e) => e.toLowerCase()).toSet();
    final shared = bot.interests.where((i) => mine.contains(i.toLowerCase())).toList();
    final topic = shared.isNotEmpty
        ? shared.first
        : (bot.interests.isNotEmpty ? bot.interests.first : 'music');
    final shortType = user.typeName.replaceFirst('The ', '');
    final options = [
      'Ha, I was just thinking about ${topic.toLowerCase()}! What got you into it?',
      'Love that. Any ${topic.toLowerCase()} recommendations for me?',
      "That's such a $shortType thing to say.",
      'Okay, you have my attention. Tell me more!',
      'Haha yes! We should plan something this weekend.',
    ];
    return options[_rng.nextInt(options.length)];
  }
}

final AppStore store = AppStore();
