import 'dart:math';

import '../data/models.dart';
import '../quiz/personality.dart';

class MatchResult {
  MatchResult({
    required this.profile,
    required this.percent,
    required this.reason,
    required this.sharedInterests,
    required this.sameCity,
  });

  final Profile profile;
  final int percent;
  final String reason;
  final List<String> sharedInterests;
  final bool sameCity;
}

/// Rule-based Vibe Match (no AI): 70% similarity of the five tiles,
/// 30% shared interests. Every match comes with a short explanation.
List<MatchResult> rankMatches(Profile me, List<Profile> others) {
  final results = <MatchResult>[];
  final mine = me.interests.map((e) => e.toLowerCase()).toSet();

  for (final other in others) {
    if (other.id == me.id) continue;
    final tiles = _cosine(me.scores, other.scores);
    final interests = _jaccard(me.interests, other.interests);
    final percent = ((0.7 * tiles + 0.3 * interests) * 100).round();
    final shared = other.interests.where((i) => mine.contains(i.toLowerCase())).toList();
    final sameCity = me.city.trim().isNotEmpty &&
        me.city.trim().toLowerCase() == other.city.trim().toLowerCase();
    results.add(MatchResult(
      profile: other,
      percent: percent,
      reason: _reason(me, other, shared),
      sharedInterests: shared,
      sameCity: sameCity,
    ));
  }
  results.sort((a, b) => b.percent.compareTo(a.percent));
  return results;
}

double _cosine(Map<Trait, int> a, Map<Trait, int> b) {
  double dot = 0, normA = 0, normB = 0;
  for (final t in Trait.values) {
    final x = (a[t] ?? 0).toDouble();
    final y = (b[t] ?? 0).toDouble();
    dot += x * y;
    normA += x * x;
    normB += y * y;
  }
  if (normA == 0 || normB == 0) return 0;
  return dot / (sqrt(normA) * sqrt(normB));
}

double _jaccard(List<String> a, List<String> b) {
  final setA = a.map((e) => e.toLowerCase()).toSet();
  final setB = b.map((e) => e.toLowerCase()).toSet();
  final union = setA.union(setB).length;
  if (union == 0) return 0;
  return setA.intersection(setB).length / union;
}

String _reason(Profile me, Profile other, List<String> shared) {
  final parts = <String>[];

  final sharedTraits = me.topTraits.where((t) => other.topTraits.contains(t)).toList();
  if (sharedTraits.isNotEmpty) {
    final names = sharedTraits.map((t) => t.label.toLowerCase()).join(' and ');
    parts.add('You both lead with $names');
  }
  if (shared.isNotEmpty) {
    parts.add('You both like ${shared.join(', ')}');
  }
  if (parts.isEmpty) {
    parts.add('Your mosaics are different, which can make a great mix');
  }
  return "${parts.join('. ')}.";
}
