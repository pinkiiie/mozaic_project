import '../quiz/personality.dart';

class Profile {
  Profile({
    required this.id,
    required this.username,
    this.displayName,
    this.city,
    this.bio,
    required this.interests,
    required this.scores,
    required this.personalityType,
  });

  final String id;
  final String username;
  final String? displayName;
  final String? city;
  final String? bio;
  final List<String> interests;
  final Map<Trait, int> scores;
  final String personalityType;

  String get name {
    final n = displayName;
    return (n != null && n.trim().isNotEmpty) ? n : username;
  }

  List<Trait> get topTraits {
    final ranked = rankTraits(scores);
    return [ranked[0], ranked[1]];
  }

  factory Profile.fromMap(Map<String, dynamic> m) {
    final raw = (m['scores'] as Map?) ?? {};
    return Profile(
      id: m['id'] as String,
      username: m['username'] as String,
      displayName: m['display_name'] as String?,
      city: m['city'] as String?,
      bio: m['bio'] as String?,
      interests: ((m['interests'] as List?) ?? const []).map((e) => e.toString()).toList(),
      scores: {for (final t in Trait.values) t: (raw[t.name] as num?)?.toInt() ?? 0},
      personalityType: (m['personality_type'] as String?) ?? '',
    );
  }
}

class Post {
  Post({
    required this.id,
    required this.body,
    required this.createdAt,
    required this.authorName,
    required this.authorUsername,
    required this.authorType,
  });

  final String id;
  final String body;
  final DateTime createdAt;
  final String authorName;
  final String authorUsername;
  final String authorType;
}
