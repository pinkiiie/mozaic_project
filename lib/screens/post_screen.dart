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

/// One post with its comments.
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
    store.addComment(widget.postId, _controller.text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: TabScaffold(
        child: ListenableBuilder(
          listenable: store,
          builder: (context, _) {
            final post = store.postById(widget.postId);
            if (post == null) {
              return const Center(child: Text('This post is no longer available.'));
            }
            final comments = List.of(post.comments)
              ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                  ),
                ),
                PostCard(post: post, openOnTap: false),
                const SizedBox(height: 16),
                Text('Comments', style: MozaicTheme.display(20)),
                const SizedBox(height: 10),
                if (comments.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Text('No comments yet. Say something nice!'),
                  ),
                for (final c in comments) _commentTile(context, c),
                const SizedBox(height: 12),
                GlassCard(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: _controller,
                        minLines: 1,
                        maxLines: 3,
                        onSubmitted: (_) => _send(),
                        decoration: const InputDecoration(
                          hintText: 'Write a comment...',
                          border: InputBorder.none,
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: SizedBox(
                          width: 120,
                          child: PrimaryButton(label: 'Send', onPressed: _send),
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
              child: Avatar(name: name, typeName: author?.typeName ?? '', size: 36),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$name · ${timeAgo(comment.createdAt)}',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(comment.body, style: const TextStyle(fontSize: 15, height: 1.35)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
