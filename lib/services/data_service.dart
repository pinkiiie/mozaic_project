import 'package:flutter/foundation.dart';

import '../config.dart';
import '../models/profile.dart';

/// Keeps the logged-in user's profile in one place so every screen can listen.
class MyProfile {
  static final ValueNotifier<Profile?> notifier = ValueNotifier<Profile?>(null);

  static Future<void> reload() async {
    notifier.value = await fetchMyProfile();
  }

  static void clear() => notifier.value = null;
}

Future<Profile?> fetchMyProfile() async {
  final user = supabase.auth.currentUser;
  if (user == null) return null;
  final row = await supabase.from('profiles').select().eq('user_id', user.id).maybeSingle();
  return row == null ? null : Profile.fromMap(row);
}

Future<List<Profile>> fetchAllProfiles() async {
  final rows = await supabase.from('profiles').select().limit(200);
  return rows.map<Profile>((r) => Profile.fromMap(r)).toList();
}

Future<List<Post>> fetchPosts() async {
  final rows = await supabase
      .from('posts')
      .select('id, body, created_at, profiles(username, display_name, personality_type)')
      .order('created_at', ascending: false)
      .limit(50);

  return rows.map<Post>((r) {
    final author = (r['profiles'] as Map?) ?? {};
    final display = author['display_name'] as String?;
    final username = (author['username'] as String?) ?? 'someone';
    return Post(
      id: r['id'].toString(),
      body: r['body'] as String,
      createdAt: DateTime.parse(r['created_at'] as String).toLocal(),
      authorName: (display != null && display.trim().isNotEmpty) ? display : username,
      authorUsername: username,
      authorType: (author['personality_type'] as String?) ?? '',
    );
  }).toList();
}

Future<void> createPost(String authorProfileId, String body) async {
  await supabase.from('posts').insert({'author_id': authorProfileId, 'body': body});
}

String timeAgo(DateTime t) {
  final d = DateTime.now().difference(t);
  if (d.inMinutes < 1) return 'now';
  if (d.inMinutes < 60) return '${d.inMinutes}m';
  if (d.inHours < 24) return '${d.inHours}h';
  return '${d.inDays}d';
}
