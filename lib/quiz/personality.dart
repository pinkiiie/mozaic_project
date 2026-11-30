import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// The five tiles of the Personality Type (inspired by the Big Five).
enum Trait { openness, conscientiousness, extraversion, agreeableness, stability }

extension TraitInfo on Trait {
  String get label => switch (this) {
        Trait.openness => 'Openness',
        Trait.conscientiousness => 'Conscientiousness',
        Trait.extraversion => 'Extraversion',
        Trait.agreeableness => 'Agreeableness',
        Trait.stability => 'Emotional stability',
      };

  Color get color => switch (this) {
        Trait.openness => MozaicColors.violet,
        Trait.conscientiousness => MozaicColors.lavender,
        Trait.extraversion => MozaicColors.orchid,
        Trait.agreeableness => MozaicColors.mint,
        Trait.stability => MozaicColors.cream,
      };

  /// Used in the tie-break question.
  String get tieBreakText => switch (this) {
        Trait.openness => 'I love new ideas and unusual things.',
        Trait.conscientiousness => 'I like plans, details and finishing what I start.',
        Trait.extraversion => 'I get my energy from people and the spotlight.',
        Trait.agreeableness => 'I care about the people around me.',
        Trait.stability => 'I stay calm and keep my balance.',
      };
}

class PersonalityType {
  const PersonalityType(this.name, this.description, this.first, this.second);

  final String name;
  final String description;
  final Trait first;
  final Trait second;
}

/// The ten Mozaic Types: every pair of the five tiles.
const personalityTypes = <PersonalityType>[
  PersonalityType('The Spark', 'Curious and outgoing; always trying something new with company.', Trait.openness, Trait.extraversion),
  PersonalityType('The Dreamweaver', 'Imaginative and warm; builds worlds others want to join.', Trait.openness, Trait.agreeableness),
  PersonalityType('The Wanderer', 'Curious and calm; explores ideas at their own pace.', Trait.openness, Trait.stability),
  PersonalityType('The Maker', 'Creative and disciplined; turns ideas into finished projects.', Trait.openness, Trait.conscientiousness),
  PersonalityType('The Curator', 'Organized and social; shares carefully chosen moments.', Trait.conscientiousness, Trait.extraversion),
  PersonalityType('The Keeper', 'Reliable and caring; remembers what matters to friends.', Trait.conscientiousness, Trait.agreeableness),
  PersonalityType('The Anchor', 'Steady and focused; the calm center of a friend group.', Trait.conscientiousness, Trait.stability),
  PersonalityType('The Connector', 'Sociable and kind; brings people together.', Trait.extraversion, Trait.agreeableness),
  PersonalityType('The Headliner', 'Confident and energetic; comfortable in the spotlight.', Trait.extraversion, Trait.stability),
  PersonalityType('The Haven', 'Warm and calm; makes others feel at ease.', Trait.agreeableness, Trait.stability),
];

PersonalityType typeFor(Trait a, Trait b) {
  return personalityTypes.firstWhere(
    (t) => (t.first == a && t.second == b) || (t.first == b && t.second == a),
  );
}

/// Traits sorted from highest to lowest score (ties keep a fixed order).
List<Trait> rankTraits(Map<Trait, int> scores) {
  final list = Trait.values.toList();
  list.sort((a, b) {
    final byScore = (scores[b] ?? 0).compareTo(scores[a] ?? 0);
    return byScore != 0 ? byScore : a.index.compareTo(b.index);
  });
  return list;
}

/// If the 2nd and 3rd traits have the same score, the Personality Type is
/// not clear yet. Returns the traits that are tied for the last top-two spot.
List<Trait> tiedTraits(Map<Trait, int> scores) {
  final ranked = rankTraits(scores);
  final second = scores[ranked[1]] ?? 0;
  final third = scores[ranked[2]] ?? 0;
  if (second != third) return [];
  return Trait.values.where((t) => (scores[t] ?? 0) == second).toList();
}

/// Color of a type's first tile, used for avatars and accents.
Color colorForType(String typeName) {
  for (final t in personalityTypes) {
    if (t.name == typeName) return t.first.color;
  }
  return MozaicColors.lavender;
}

String descriptionForType(String typeName) {
  for (final t in personalityTypes) {
    if (t.name == typeName) return t.description;
  }
  return '';
}
