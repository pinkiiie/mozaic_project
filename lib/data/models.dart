import '../quiz/personality.dart';

class Profile {
  Profile({
    required this.id,
    required this.username,
    this.displayName = '',
    this.city = '',
    this.bio = '',
    List<String>? interests,
    required this.scores,
    required this.typeName,
    this.birthYear,
    this.themeId = 'lavender',
    List<String>? blocks,
    List<String>? favorites,
    this.quote = '',
    this.isSeed = false,
  })  : interests = interests ?? [],
        blocks = blocks ?? ['about', 'mosaic', 'interests'],
        favorites = favorites ?? [];

  final String id;
  String username;
  String displayName;
  String city;
  String bio;
  List<String> interests;
  Map<Trait, int> scores;
  String typeName;
  int? birthYear;
  String themeId;
  List<String> blocks;
  List<String> favorites;
  String quote;
  final bool isSeed;

  String get name => displayName.trim().isNotEmpty ? displayName : username;

  List<Trait> get topTraits {
    final ranked = rankTraits(scores);
    return [ranked[0], ranked[1]];
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'displayName': displayName,
        'city': city,
        'bio': bio,
        'interests': interests,
        'scores': {for (final t in Trait.values) t.name: scores[t] ?? 0},
        'typeName': typeName,
        'birthYear': birthYear,
        'themeId': themeId,
        'blocks': blocks,
        'favorites': favorites,
        'quote': quote,
        'isSeed': isSeed,
      };

  factory Profile.fromJson(Map<String, dynamic> j) {
    final raw = (j['scores'] as Map?) ?? {};
    return Profile(
      id: j['id'] as String,
      username: j['username'] as String,
      displayName: (j['displayName'] as String?) ?? '',
      city: (j['city'] as String?) ?? '',
      bio: (j['bio'] as String?) ?? '',
      interests: ((j['interests'] as List?) ?? []).map((e) => e.toString()).toList(),
      scores: {for (final t in Trait.values) t: (raw[t.name] as num?)?.toInt() ?? 0},
      typeName: (j['typeName'] as String?) ?? '',
      birthYear: (j['birthYear'] as num?)?.toInt(),
      themeId: (j['themeId'] as String?) ?? 'lavender',
      blocks: ((j['blocks'] as List?) ?? ['about', 'mosaic', 'interests'])
          .map((e) => e.toString())
          .toList(),
      favorites: ((j['favorites'] as List?) ?? []).map((e) => e.toString()).toList(),
      quote: (j['quote'] as String?) ?? '',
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

class Post {
  Post({
    required this.id,
    required this.authorId,
    required this.body,
    required this.createdAt,
    Set<String>? likedBy,
    List<Comment>? comments,
  })  : likedBy = likedBy ?? <String>{},
        comments = comments ?? <Comment>[];

  final String id;
  final String authorId;
  final String body;
  final int createdAt;
  final Set<String> likedBy;
  final List<Comment> comments;

  Map<String, dynamic> toJson() => {
        'id': id,
        'authorId': authorId,
        'body': body,
        'createdAt': createdAt,
        'likedBy': likedBy.toList(),
        'comments': comments.map((c) => c.toJson()).toList(),
      };

  factory Post.fromJson(Map<String, dynamic> j) => Post(
        id: j['id'] as String,
        authorId: j['authorId'] as String,
        body: j['body'] as String,
        createdAt: (j['createdAt'] as num).toInt(),
        likedBy: ((j['likedBy'] as List?) ?? []).map((e) => e.toString()).toSet(),
        comments: ((j['comments'] as List?) ?? [])
            .map((e) => Comment.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class Message {
  Message({
    required this.id,
    required this.fromId,
    required this.toId,
    required this.body,
    required this.createdAt,
    this.read = false,
  });

  final String id;
  final String fromId;
  final String toId;
  final String body;
  final int createdAt;
  bool read;

  Map<String, dynamic> toJson() => {
        'id': id,
        'fromId': fromId,
        'toId': toId,
        'body': body,
        'createdAt': createdAt,
        'read': read,
      };

  factory Message.fromJson(Map<String, dynamic> j) => Message(
        id: j['id'] as String,
        fromId: j['fromId'] as String,
        toId: j['toId'] as String,
        body: j['body'] as String,
        createdAt: (j['createdAt'] as num).toInt(),
        read: (j['read'] as bool?) ?? false,
      );
}

/// A connection between two people. status: 'requested' or 'connected'.
class Connection {
  Connection({required this.a, required this.b, required this.status});

  final String a; // who sent the request
  final String b; // who received it
  String status;

  Map<String, dynamic> toJson() => {'a': a, 'b': b, 'status': status};

  factory Connection.fromJson(Map<String, dynamic> j) =>
      Connection(a: j['a'] as String, b: j['b'] as String, status: j['status'] as String);
}
