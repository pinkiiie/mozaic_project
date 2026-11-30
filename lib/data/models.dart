import 'package:material_ui/material_ui.dart';

import '../quiz/personality.dart';
import 'music_catalog.dart';

/// Complete MySpace-level visual styling for a user's profile page.
/// Supports a user-defined custom palette of up to 5 hex/color-picker colors,
/// custom fonts, Y2K patterns, card frames, cover banners, stickers, and marquee ticker.
class ProfileStyle {
  ProfileStyle({
    List<int>? paletteColors,
    int? accentColor,
    int? secondaryColor,
    this.customBgColor = 0, // 0 = follow app Light/Dark theme canvas
    this.bgPattern = 'stars',
    this.cardStyle = 'chrome',
    this.displayFont = 'audiowide',
    this.bodyFont = 'plusJakarta',
    this.cornerRadius = 22.0,
    this.cardOpacity = 0.14,
    this.headerLayout = 'banner',
    this.avatarShape = 'starRing',
    this.coverMediaId = 'photo_minidisc',
    this.marqueeText = '',
    List<String>? pinnedStickers,
  })  : paletteColors = _normalizePalette(paletteColors, accentColor, secondaryColor),
        pinnedStickers = pinnedStickers ?? <String>[];

  static List<int> _normalizePalette(List<int>? palette, int? accent, int? secondary) {
    if (palette != null && palette.isNotEmpty) {
      return palette.take(5).toList();
    }
    return [
      accent ?? 0xFFB39EF7,
      secondary ?? 0xFF96FEE2,
      0xFFD574F1,
    ];
  }

  /// User-defined color palette (1 to 5 colors via HSV picker or hex input).
  List<int> paletteColors;
  int customBgColor;
  String bgPattern;
  String cardStyle;
  String displayFont;
  String bodyFont;
  double cornerRadius;
  double cardOpacity;
  String headerLayout;
  String avatarShape;
  String coverMediaId;
  String marqueeText;
  List<String> pinnedStickers;

  Color get accent => Color(paletteColors.isNotEmpty ? paletteColors[0] : 0xFFB39EF7);
  Color get secondary => Color(paletteColors.length > 1
      ? paletteColors[1]
      : (paletteColors.isNotEmpty ? paletteColors[0] : 0xFF96FEE2));
  Color get tertiary => Color(paletteColors.length > 2
      ? paletteColors[2]
      : (Color.lerp(accent, secondary, 0.5) ?? accent).toARGB32());

  int get accentColor => accent.toARGB32();
  int get secondaryColor => secondary.toARGB32();

  Color? get customBg => customBgColor == 0 ? null : Color(customBgColor);

  List<Color> get palette => [for (final c in paletteColors) Color(c)];

  List<Color> get glows {
    if (paletteColors.length >= 3) {
      return [Color(paletteColors[0]), Color(paletteColors[1]), Color(paletteColors[2])];
    }
    return [accent, secondary, tertiary];
  }

  ProfileStyle copy() => ProfileStyle(
        paletteColors: List<int>.of(paletteColors),
        customBgColor: customBgColor,
        bgPattern: bgPattern,
        cardStyle: cardStyle,
        displayFont: displayFont,
        bodyFont: bodyFont,
        cornerRadius: cornerRadius,
        cardOpacity: cardOpacity,
        headerLayout: headerLayout,
        avatarShape: avatarShape,
        coverMediaId: coverMediaId,
        marqueeText: marqueeText,
        pinnedStickers: List<String>.of(pinnedStickers),
      );

  Map<String, dynamic> toJson() => {
        'paletteColors': paletteColors,
        'accentColor': accentColor,
        'secondaryColor': secondaryColor,
        'customBgColor': customBgColor,
        'bgPattern': bgPattern,
        'cardStyle': cardStyle,
        'displayFont': displayFont,
        'bodyFont': bodyFont,
        'cornerRadius': cornerRadius,
        'cardOpacity': cardOpacity,
        'headerLayout': headerLayout,
        'avatarShape': avatarShape,
        'coverMediaId': coverMediaId,
        'marqueeText': marqueeText,
        'pinnedStickers': pinnedStickers,
      };

  factory ProfileStyle.fromJson(Map<String, dynamic>? j) {
    if (j == null) return ProfileStyle();
    final rawPalette = (j['paletteColors'] as List?)?.map((e) => (e as num).toInt()).toList();
    return ProfileStyle(
      paletteColors: rawPalette,
      accentColor: (j['accentColor'] as num?)?.toInt(),
      secondaryColor: (j['secondaryColor'] as num?)?.toInt(),
      customBgColor: (j['customBgColor'] as num?)?.toInt() ?? 0,
      bgPattern: (j['bgPattern'] as String?) ?? 'stars',
      cardStyle: (j['cardStyle'] as String?) ?? 'chrome',
      displayFont: (j['displayFont'] as String?) ?? 'audiowide',
      bodyFont: (j['bodyFont'] as String?) ?? 'plusJakarta',
      cornerRadius: (j['cornerRadius'] as num?)?.toDouble() ?? 22.0,
      cardOpacity: (j['cardOpacity'] as num?)?.toDouble() ?? 0.14,
      headerLayout: (j['headerLayout'] as String?) ?? 'banner',
      avatarShape: (j['avatarShape'] as String?) ?? 'starRing',
      coverMediaId: (j['coverMediaId'] as String?) ?? '',
      marqueeText: (j['marqueeText'] as String?) ?? '',
      pinnedStickers: ((j['pinnedStickers'] as List?) ?? []).map((e) => e.toString()).toList(),
    );
  }
}

/// A single customizable, reorderable block on a user's MySpace-style profile.
class ProfileBlock {
  ProfileBlock({
    required this.id,
    required this.type,
    required this.title,
    this.visible = true,
    this.accentOverride = 0,
    Map<String, dynamic>? data,
  }) : data = data ?? <String, dynamic>{};

  final String id;
  final String type;
  String title;
  bool visible;
  int accentOverride;
  Map<String, dynamic> data;

  Color? get accent => accentOverride == 0 ? null : Color(accentOverride);

  ProfileBlock copy() => ProfileBlock(
        id: id,
        type: type,
        title: title,
        visible: visible,
        accentOverride: accentOverride,
        data: _deepCopyMap(data),
      );

  static Map<String, dynamic> _deepCopyMap(Map<String, dynamic> src) {
    final out = <String, dynamic>{};
    src.forEach((k, v) {
      if (v is Map<String, dynamic>) {
        out[k] = _deepCopyMap(v);
      } else if (v is Map) {
        out[k] = Map<String, dynamic>.from(v);
      } else if (v is List) {
        out[k] = v.map((e) => e is Map ? Map<String, dynamic>.from(e) : e).toList();
      } else {
        out[k] = v;
      }
    });
    return out;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'title': title,
        'visible': visible,
        'accentOverride': accentOverride,
        'data': data,
      };

  factory ProfileBlock.fromJson(Map<String, dynamic> j) => ProfileBlock(
        id: (j['id'] as String?) ?? 'blk',
        type: (j['type'] as String?) ?? 'custom_note',
        title: (j['title'] as String?) ?? 'Block',
        visible: (j['visible'] as bool?) ?? true,
        accentOverride: (j['accentOverride'] as num?)?.toInt() ?? 0,
        data: Map<String, dynamic>.from((j['data'] as Map?) ?? {}),
      );
}

/// Public MySpace-style Guestbook / Wall entry signed by a visitor.
class GuestbookEntry {
  GuestbookEntry({
    required this.id,
    required this.authorId,
    required this.body,
    required this.createdAt,
    this.stickerId = '',
  });

  final String id;
  final String authorId;
  final String body;
  final int createdAt;
  final String stickerId;

  Map<String, dynamic> toJson() => {
        'id': id,
        'authorId': authorId,
        'body': body,
        'createdAt': createdAt,
        'stickerId': stickerId,
      };

  factory GuestbookEntry.fromJson(Map<String, dynamic> j) => GuestbookEntry(
        id: j['id'] as String,
        authorId: j['authorId'] as String,
        body: j['body'] as String,
        createdAt: (j['createdAt'] as num).toInt(),
        stickerId: (j['stickerId'] as String?) ?? '',
      );
}

/// Short live status bubble displayed in the Feed & Messages top strip.
class VibeNote {
  VibeNote({
    required this.text,
    this.mood = '✦',
    this.trackId = '',
    required this.updatedAt,
  });

  String text;
  String mood;
  String trackId;
  int updatedAt;

  Map<String, dynamic> toJson() => {
        'text': text,
        'mood': mood,
        'trackId': trackId,
        'updatedAt': updatedAt,
      };

  factory VibeNote.fromJson(Map<String, dynamic> j) => VibeNote(
        text: (j['text'] as String?) ?? '',
        mood: (j['mood'] as String?) ?? '✦',
        trackId: (j['trackId'] as String?) ?? '',
        updatedAt: (j['updatedAt'] as num?)?.toInt() ?? DateTime.now().millisecondsSinceEpoch,
      );
}

class Profile {
  Profile({
    required this.id,
    required this.username,
    this.displayName = '',
    this.pronouns = '',
    this.city = '',
    this.bio = '',
    this.statusLine = '',
    this.badge = '',
    this.avatarMediaId = '',
    List<String>? interests,
    required this.scores,
    required this.typeName,
    this.birthYear,
    ProfileStyle? style,
    MusicTrack? anthem,
    List<MusicTrack>? playlist,
    this.playlistTitle = 'My Rotation',
    List<ProfileBlock>? customBlocks,
    List<String>? topFriends,
    List<GuestbookEntry>? guestbook,
    this.vibeNote,
    this.isOnline = false,
    this.isSeed = false,
  })  : interests = interests ?? [],
        style = style ?? ProfileStyle(),
        playlist = playlist ?? (anthem != null ? [anthem] : <MusicTrack>[]),
        customBlocks = customBlocks ?? _defaultBlocks(),
        topFriends = topFriends ?? [],
        guestbook = guestbook ?? [];

  static List<ProfileBlock> _defaultBlocks() => [
        ProfileBlock(id: 'blk_anthem', type: 'anthem', title: 'Now Spinning'),
        ProfileBlock(id: 'blk_about', type: 'about', title: 'About Me'),
        ProfileBlock(id: 'blk_top_friends', type: 'top_friends', title: 'Top 4 Orbit'),
        ProfileBlock(id: 'blk_mosaic', type: 'mosaic', title: 'My Mosaic'),
        ProfileBlock(id: 'blk_interests', type: 'interests', title: 'Tags & Hyperfixations'),
        ProfileBlock(id: 'blk_guestbook', type: 'guestbook', title: 'Sign My Wall'),
      ];

  final String id;
  String username;
  String displayName;
  String pronouns;
  String city;
  String bio;
  String statusLine;
  String badge;
  String avatarMediaId;
  List<String> interests;
  Map<Trait, int> scores;
  String typeName;
  int? birthYear;
  ProfileStyle style;
  String playlistTitle;
  List<MusicTrack> playlist;
  List<ProfileBlock> customBlocks;
  List<String> topFriends;
  List<GuestbookEntry> guestbook;
  VibeNote? vibeNote;
  bool isOnline;
  final bool isSeed;

  MusicTrack? get anthem => playlist.isEmpty ? null : playlist.first;

  String get name => displayName.trim().isNotEmpty ? displayName : username;

  List<Trait> get topTraits {
    final ranked = rankTraits(scores);
    return [ranked[0], ranked[1]];
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'displayName': displayName,
        'pronouns': pronouns,
        'city': city,
        'bio': bio,
        'statusLine': statusLine,
        'badge': badge,
        'avatarMediaId': avatarMediaId,
        'interests': interests,
        'scores': {for (final t in Trait.values) t.name: scores[t] ?? 0},
        'typeName': typeName,
        'birthYear': birthYear,
        'style': style.toJson(),
        'playlistTitle': playlistTitle,
        'playlist': playlist.map((t) => t.toJson()).toList(),
        'customBlocks': customBlocks.map((b) => b.toJson()).toList(),
        'topFriends': topFriends,
        'guestbook': guestbook.map((g) => g.toJson()).toList(),
        'vibeNote': vibeNote?.toJson(),
        'isOnline': isOnline,
        'isSeed': isSeed,
      };

  factory Profile.fromJson(Map<String, dynamic> j) {
    final raw = (j['scores'] as Map?) ?? {};
    final rawBlocks = j['customBlocks'] as List?;
    final rawPlaylist = j['playlist'] as List?;
    final legacyAnthem =
        j['anthem'] == null ? null : MusicTrack.fromJson(j['anthem'] as Map<String, dynamic>);

    return Profile(
      id: j['id'] as String,
      username: j['username'] as String,
      displayName: (j['displayName'] as String?) ?? '',
      pronouns: (j['pronouns'] as String?) ?? '',
      city: (j['city'] as String?) ?? '',
      bio: (j['bio'] as String?) ?? '',
      statusLine: (j['statusLine'] as String?) ?? '',
      badge: (j['badge'] as String?) ?? '',
      avatarMediaId: (j['avatarMediaId'] as String?) ?? '',
      interests: ((j['interests'] as List?) ?? []).map((e) => e.toString()).toList(),
      scores: {for (final t in Trait.values) t: (raw[t.name] as num?)?.toInt() ?? 0},
      typeName: (j['typeName'] as String?) ?? '',
      birthYear: (j['birthYear'] as num?)?.toInt(),
      style: ProfileStyle.fromJson(j['style'] as Map<String, dynamic>?),
      playlistTitle: (j['playlistTitle'] as String?) ?? 'My Rotation',
      playlist: rawPlaylist != null
          ? rawPlaylist.map((e) => MusicTrack.fromJson(e as Map<String, dynamic>)).toList()
          : (legacyAnthem != null ? [legacyAnthem] : []),
      customBlocks: rawBlocks == null
          ? null
          : rawBlocks.map((e) => ProfileBlock.fromJson(e as Map<String, dynamic>)).toList(),
      topFriends: ((j['topFriends'] as List?) ?? []).map((e) => e.toString()).toList(),
      guestbook: ((j['guestbook'] as List?) ?? [])
          .map((e) => GuestbookEntry.fromJson(e as Map<String, dynamic>))
          .toList(),
      vibeNote:
          j['vibeNote'] == null ? null : VibeNote.fromJson(j['vibeNote'] as Map<String, dynamic>),
      isOnline: (j['isOnline'] as bool?) ?? false,
      isSeed: (j['isSeed'] as bool?) ?? false,
    );
  }
}

class Account {
  Account({required this.email, required this.passwordHash, required this.profileId});

  final String email;
  final String passwordHash;
  final String profileId;

  Map<String, dynamic> toJson() =>
      {'email': email, 'passwordHash': passwordHash, 'profileId': profileId};

  factory Account.fromJson(Map<String, dynamic> j) => Account(
        email: j['email'] as String,
        passwordHash: j['passwordHash'] as String,
        profileId: j['profileId'] as String,
      );
}

class Comment {
  Comment({
    required this.id,
    required this.authorId,
    required this.body,
    required this.createdAt,
  });

  final String id;
  final String authorId;
  final String body;
  final int createdAt;

  Map<String, dynamic> toJson() =>
      {'id': id, 'authorId': authorId, 'body': body, 'createdAt': createdAt};

  factory Comment.fromJson(Map<String, dynamic> j) => Comment(
        id: j['id'] as String,
        authorId: j['authorId'] as String,
        body: j['body'] as String,
        createdAt: (j['createdAt'] as num).toInt(),
      );
}

/// Rich Instagram x MySpace Post (Photo carousels, Song drops, Styled Bulletins, Polls — NO Reels).
class Post {
  Post({
    required this.id,
    required this.authorId,
    required this.body,
    required this.createdAt,
    this.kind = 'bulletin',
    List<String>? mediaIds,
    this.track,
    this.location = '',
    this.moodTag = '',
    this.pollQuestion = '',
    List<String>? pollOptions,
    Map<String, int>? pollVotes,
    Set<String>? likedBy,
    Set<String>? savedBy,
    List<Comment>? comments,
  })  : mediaIds = mediaIds ?? <String>[],
        pollOptions = pollOptions ?? <String>[],
        pollVotes = pollVotes ?? <String, int>{},
        likedBy = likedBy ?? <String>{},
        savedBy = savedBy ?? <String>{},
        comments = comments ?? <Comment>[];

  final String id;
  final String authorId;
  final String body;
  final int createdAt;
  final String kind;
  final List<String> mediaIds;
  final MusicTrack? track;
  final String location;
  final String moodTag;
  final String pollQuestion;
  final List<String> pollOptions;
  final Map<String, int> pollVotes;
  final Set<String> likedBy;
  final Set<String> savedBy;
  final List<Comment> comments;

  Map<String, dynamic> toJson() => {
        'id': id,
        'authorId': authorId,
        'body': body,
        'createdAt': createdAt,
        'kind': kind,
        'mediaIds': mediaIds,
        'track': track?.toJson(),
        'location': location,
        'moodTag': moodTag,
        'pollQuestion': pollQuestion,
        'pollOptions': pollOptions,
        'pollVotes': pollVotes,
        'likedBy': likedBy.toList(),
        'savedBy': savedBy.toList(),
        'comments': comments.map((c) => c.toJson()).toList(),
      };

  factory Post.fromJson(Map<String, dynamic> j) {
    final rawVotes = (j['pollVotes'] as Map?) ?? {};
    return Post(
      id: j['id'] as String,
      authorId: j['authorId'] as String,
      body: (j['body'] as String?) ?? '',
      createdAt: (j['createdAt'] as num).toInt(),
      kind: (j['kind'] as String?) ?? 'bulletin',
      mediaIds: ((j['mediaIds'] as List?) ?? []).map((e) => e.toString()).toList(),
      track: j['track'] == null ? null : MusicTrack.fromJson(j['track'] as Map<String, dynamic>),
      location: (j['location'] as String?) ?? '',
      moodTag: (j['moodTag'] as String?) ?? '',
      pollQuestion: (j['pollQuestion'] as String?) ?? '',
      pollOptions: ((j['pollOptions'] as List?) ?? []).map((e) => e.toString()).toList(),
      pollVotes: {for (final e in rawVotes.entries) e.key.toString(): (e.value as num).toInt()},
      likedBy: ((j['likedBy'] as List?) ?? []).map((e) => e.toString()).toSet(),
      savedBy: ((j['savedBy'] as List?) ?? []).map((e) => e.toString()).toSet(),
      comments: ((j['comments'] as List?) ?? [])
          .map((e) => Comment.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

/// Rich DM message supporting text, tracks, photos, Y2K stickers, voice memos, nudges, replies & reactions.
class Message {
  Message({
    required this.id,
    required this.fromId,
    required this.toId,
    required this.body,
    required this.createdAt,
    this.kind = 'text',
    this.mediaRef = '',
    this.track,
    this.voiceSeconds = 0,
    this.replyToId = '',
    this.replyPreview = '',
    Map<String, String>? reactions,
    this.read = false,
  }) : reactions = reactions ?? <String, String>{};

  final String id;
  final String fromId;
  final String toId;
  final String body;
  final int createdAt;
  final String kind;
  final String mediaRef;
  final MusicTrack? track;
  final int voiceSeconds;
  final String replyToId;
  final String replyPreview;
  final Map<String, String> reactions;
  bool read;

  String get inboxPreview {
    switch (kind) {
      case 'song':
        return '♪ Shared "${track?.title ?? 'a track'}"';
      case 'photo':
        return 'Sent a photo';
      case 'sticker':
        return 'Sent a Y2K sticker';
      case 'voice':
        return 'Voice note (${voiceSeconds}s)';
      case 'nudge':
        return 'Sent a Vibe Ping!';
      case 'post_share':
        return 'Shared a post';
      case 'card_share':
        return 'Shared a Mozaic Card';
      default:
        return body;
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'fromId': fromId,
        'toId': toId,
        'body': body,
        'createdAt': createdAt,
        'kind': kind,
        'mediaRef': mediaRef,
        'track': track?.toJson(),
        'voiceSeconds': voiceSeconds,
        'replyToId': replyToId,
        'replyPreview': replyPreview,
        'reactions': reactions,
        'read': read,
      };

  factory Message.fromJson(Map<String, dynamic> j) {
    final rawReacts = (j['reactions'] as Map?) ?? {};
    return Message(
      id: j['id'] as String,
      fromId: j['fromId'] as String,
      toId: j['toId'] as String,
      body: (j['body'] as String?) ?? '',
      createdAt: (j['createdAt'] as num).toInt(),
      kind: (j['kind'] as String?) ?? 'text',
      mediaRef: (j['mediaRef'] as String?) ?? '',
      track: j['track'] == null ? null : MusicTrack.fromJson(j['track'] as Map<String, dynamic>),
      voiceSeconds: (j['voiceSeconds'] as num?)?.toInt() ?? 0,
      replyToId: (j['replyToId'] as String?) ?? '',
      replyPreview: (j['replyPreview'] as String?) ?? '',
      reactions: {for (final e in rawReacts.entries) e.key.toString(): e.value.toString()},
      read: (j['read'] as bool?) ?? false,
    );
  }
}

/// A connection between two people. status: 'requested' or 'connected'.
class Connection {
  Connection({required this.a, required this.b, required this.status});

  final String a;
  final String b;
  String status;

  Map<String, dynamic> toJson() => {'a': a, 'b': b, 'status': status};

  factory Connection.fromJson(Map<String, dynamic> j) =>
      Connection(a: j['a'] as String, b: j['b'] as String, status: j['status'] as String);
}
