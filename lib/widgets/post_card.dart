import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import '../data/models.dart';
import '../quiz/personality.dart';
import '../screens/post_screen.dart';
import '../screens/profile_screen.dart';
import '../theme.dart';
import '../utils.dart';
import 'avatar.dart';
import 'glass_card.dart';

class PostCard extends StatelessWidget {
  const PostCard({super.key, required this.post, this.openOnTap = true});

  final Post post;
  final bool openOnTap;

  @override
  Widget build(BuildContext context) {
    final author = store.profileById(post.authorId);
    final name = author?.name ?? 'Someone';
    final type = author?.typeName ?? '';
    final liked = store.me != null && post.likedBy.contains(store.me!.id);

    return GlassCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      onTap: openOnTap
          ? () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => PostScreen(postId: post.id)),
              )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: author == null
                ? null
                : () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => ProfileScreen(profileId: author.id)),
                    ),
            child: Row(
              children: [
                Avatar(name: name, typeName: type, size: 42),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                      Text(
                        '$type · ${timeAgo(post.createdAt)}',
                        style: TextStyle(
                          color: colorForType(type),
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(post.body, style: const TextStyle(fontSize: 16, height: 1.4)),
          const SizedBox(height: 6),
          Row(
            children: [
              TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: liked ? MozaicColors.orchid : Colors.white70,
                ),
                onPressed: () => store.toggleLike(post.id),
                icon: Icon(liked ? Icons.favorite : Icons.favorite_border, size: 20),
                label: Text('${post.likedBy.length}'),
              ),
              TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: Colors.white70),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => PostScreen(postId: post.id)),
                ),
                icon: const Icon(Icons.chat_bubble_outline, size: 20),
                label: Text('${post.comments.length}'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
