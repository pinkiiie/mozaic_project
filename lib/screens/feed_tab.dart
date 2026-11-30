import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../data/app_store.dart';
import '../widgets/glass_card.dart';
import '../widgets/logo_image.dart';
import '../widgets/mozaic_buttons.dart';
import '../widgets/post_card.dart';
import '../widgets/tab_scaffold.dart';

class FeedTab extends StatefulWidget {
  const FeedTab({super.key});

  @override
  State<FeedTab> createState() => _FeedTabState();
}

class _FeedTabState extends State<FeedTab> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _post() {
    store.addPost(_controller.text);
    _controller.clear();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return TabScaffold(
      child: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final posts = store.feed;
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            itemCount: posts.length + 1,
            itemBuilder: (context, i) {
              if (i == 0) return _header();
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: PostCard(post: posts[i - 1]),
              );
            },
          );
        },
      ),
    );
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: LogoImage.text(width: 150),
          ),
          const SizedBox(height: 8),
          GlassCard(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _controller,
                  minLines: 1,
                  maxLines: 3,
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
                    child: PrimaryButton(label: 'Post', onPressed: _post),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
