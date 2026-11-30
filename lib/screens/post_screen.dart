import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import '../data/models.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/avatar.dart';
import '../widgets/glass_card.dart';
import '../widgets/mozaic_buttons.dart';
import '../widgets/post_card.dart';
import '../widgets/tab_scaffold.dart';
import 'profile_screen.dart';

/// Single post detail with live dual-theme comments thread.
class PostScreen extends StatefulWidget {
  const PostScreen({super.key, required this.postId});

  final String postId;

  @override
  State<PostScreen> createState() => _PostScreenState();
}

class _PostScreenState extends State<PostScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    if (_controller.text.trim().isEmpty) return;
    store.addComment(widget.postId, _controller.text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final pal = MozaicPalette.of(context);
    return Scaffold(
      backgroundColor: pal.canvas,
      body: TabScaffold(
        child: ListenableBuilder(
          listenable: store,
          builder: (context, _) {
            final post = store.postById(widget.postId);
            if (post == null) {
              return Center(
                child: Text('This post is no longer available.', style: TextStyle(color: pal.textMuted)),
              );
            }
            final comments = List.of(post.comments)
              ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: pal.text),
                    ),
                    Text('Post & Replies', style: MozaicTheme.display(18, context: context)),
                  ],
                ),
                const SizedBox(height: 6),
                PostCard(post: post, openOnTap: false),
                const SizedBox(height: 16),
                Text('Comments (${comments.length})', style: MozaicTheme.display(18, context: context)),
                const SizedBox(height: 10),
                if (comments.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      'No comments yet. Drop the first reply!',
                      style: TextStyle(color: pal.textMuted),
                    ),
                  ),
                for (final c in comments) _commentTile(context, c),
                const SizedBox(height: 12),
                GlassCard(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: _controller,
                        minLines: 1,
                        maxLines: 3,
                        onSubmitted: (_) => _send(),
                        decoration: mozaicField(context, 'Write a reply...'),
                      ),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: SizedBox(
                          width: 124,
                          child: PrimaryButton(label: 'Reply', onPressed: _send),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _commentTile(BuildContext context, Comment comment) {
    final pal = MozaicPalette.of(context);
    final author = store.profileById(comment.authorId);
    final name = author?.name ?? 'Someone';
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: author == null
                  ? null
                  : () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => ProfileScreen(profileId: author.id)),
                      ),
              child: Avatar(
                name: name,
                typeName: author?.typeName ?? '',
                mediaId: author?.avatarMediaId ?? '',
                shape: author?.style.avatarShape ?? 'circle',
                accentColor: author?.style.accent,
                size: 38,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$name · ${timeAgo(comment.createdAt)}',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: pal.text),
                  ),
                  const SizedBox(height: 4),
                  Text(comment.body, style: TextStyle(fontSize: 14.5, height: 1.38, color: pal.text)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
