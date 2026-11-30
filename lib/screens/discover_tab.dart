import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../models/profile.dart';
import '../quiz/personality.dart';
import '../services/data_service.dart';
import '../theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/mozaic_buttons.dart';

class DiscoverTab extends StatefulWidget {
  const DiscoverTab({super.key});

  @override
  State<DiscoverTab> createState() => _DiscoverTabState();
}

class _DiscoverTabState extends State<DiscoverTab> {
  final _controller = TextEditingController();
  late Future<List<Post>> _future = fetchPosts();
  bool _posting = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final next = fetchPosts();
    setState(() => _future = next);
    await next;
  }

  Future<void> _post() async {
    final me = MyProfile.notifier.value;
    final text = _controller.text.trim();
    if (me == null || text.isEmpty) return;
    setState(() => _posting = true);
    try {
      await createPost(me.id, text);
      _controller.clear();
      await _refresh();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not post. Please try again.')),
        );
      }
    } finally {
      if (mounted) setState(() => _posting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Text('Discover', style: MozaicTheme.display(28)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: GlassCard(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _controller,
                  maxLines: 3,
                  minLines: 1,
                  inputFormatters: [LengthLimitingTextInputFormatter(280)],
                  decoration: const InputDecoration(
                    hintText: 'Share something that fits your vibe...',
                    border: InputBorder.none,
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: SizedBox(
                    width: 120,
                    child: PrimaryButton(label: 'Post', loading: _posting, onPressed: _post),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _refresh,
            child: FutureBuilder<List<Post>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      Padding(
                        padding: EdgeInsets.all(32),
                        child: Text('Could not load posts. Pull down to try again.',
                            textAlign: TextAlign.center),
                      ),
                    ],
                  );
                }
                final posts = snapshot.data ?? [];
                if (posts.isEmpty) {
                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      Padding(
                        padding: EdgeInsets.all(32),
                        child: Text('No posts yet. Be the first to share something!',
                            textAlign: TextAlign.center),
                      ),
                    ],
                  );
                }
                return ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  itemCount: posts.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) => _PostCard(post: posts[i]),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _PostCard extends StatelessWidget {
  const _PostCard({required this.post});

  final Post post;

  @override
  Widget build(BuildContext context) {
    final color = colorForType(post.authorType);
    final initial = post.authorName.isEmpty ? '?' : post.authorName[0].toUpperCase();
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: color,
            child: Text(initial,
                style: const TextStyle(color: MozaicColors.ink, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(post.authorName, style: const TextStyle(fontWeight: FontWeight.w800)),
                    if (post.authorType.isNotEmpty)
                      Text(post.authorType,
                          style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 13)),
                    Text(timeAgo(post.createdAt),
                        style: const TextStyle(color: Colors.white60, fontSize: 13)),
                  ],
                ),
                const SizedBox(height: 6),
                Text(post.body, style: const TextStyle(fontSize: 16, height: 1.35)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
