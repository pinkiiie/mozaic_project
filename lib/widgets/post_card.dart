import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import '../data/models.dart';
import '../screens/post_screen.dart';
import '../screens/profile_screen.dart';
import '../theme.dart';
import '../utils.dart';
import 'avatar.dart';
import 'glass_card.dart';
import 'music_player_card.dart';
import 'y2k_visuals.dart';

/// Rich Instagram x MySpace Feed Card (Photo Carousels with double-tap heart,
/// Playable Music Drops, Custom-Styled Bulletins, Interactive Polls — ZERO Reels).
class PostCard extends StatefulWidget {
  const PostCard({super.key, required this.post, this.openOnTap = true});

  final Post post;
  final bool openOnTap;

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> with SingleTickerProviderStateMixin {
  int _slide = 0;
  bool _showBurst = false;

  void _doubleTapLike() {
    store.ensureLiked(widget.post.id);
    setState(() => _showBurst = true);
    Future.delayed(const Duration(milliseconds: 650), () {
      if (mounted) setState(() => _showBurst = false);
    });
  }

  void _openShareSheet(BuildContext context) {
    final friends = store.connectedPeople;
    final p = MozaicPalette.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        decoration: BoxDecoration(
          color: p.surfaceElevated,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
          border: Border(top: BorderSide(color: p.borderStrong)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: p.borderStrong, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 14),
            Text('Send Post to DM', style: MozaicTheme.display(18, context: context)),
            const SizedBox(height: 12),
            if (friends.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  'Connect with someone in Vibe Match to share posts directly.',
                  style: TextStyle(color: p.textMuted),
                ),
              )
            else
              for (final friend in friends.take(6))
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Avatar(
                    name: friend.name,
                    typeName: friend.typeName,
                    mediaId: friend.avatarMediaId,
                    shape: friend.style.avatarShape,
                    accentColor: friend.style.accent,
                    size: 40,
                  ),
                  title: Text(friend.name, style: TextStyle(fontWeight: FontWeight.w700, color: p.text)),
                  subtitle: Text('@${friend.username}', style: TextStyle(color: p.textMuted, fontSize: 12)),
                  trailing: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: p.accent,
                      foregroundColor: MozaicColors.contrastOn(p.accent),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    ),
                    onPressed: () {
                      store.sendRichMessage(
                        toId: friend.id,
                        kind: 'post_share',
                        mediaRef: widget.post.id,
                        body: widget.post.body.isNotEmpty
                            ? widget.post.body
                            : 'Check out this post on Mozaic',
                      );
                      Navigator.of(ctx).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Sent to ${friend.name}')),
                      );
                    },
                    child: const Text('Send', style: TextStyle(fontWeight: FontWeight.w800)),
                  ),
                ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = MozaicPalette.of(context);
    final post = widget.post;
    final author = store.profileById(post.authorId);
    final name = author?.name ?? 'Someone';
    final type = author?.typeName ?? '';
    final authorAccent = author?.style.accent ?? p.accent;
    final readableAccent = MozaicColors.readableAccent(authorAccent, isDark: p.isDark);
    final liked = store.me != null && post.likedBy.contains(store.me!.id);
    final saved = store.me != null && post.savedBy.contains(store.me!.id);

    final metaParts = <String>[
      if (type.isNotEmpty) type,
      if (post.location.trim().isNotEmpty) post.location,
      timeAgo(post.createdAt),
    ];

    final cardStyle = post.kind == 'bulletin' ? (author?.style.cardStyle ?? 'chrome') : 'chrome';

    return GlassCard(
      padding: EdgeInsets.zero,
      radius: 22,
      cardStyle: cardStyle,
      windowTitle: cardStyle == 'window' ? '${author?.username ?? 'post'}.log' : null,
      accentColor: authorAccent,
      onTap: widget.openOnTap
          ? () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => PostScreen(postId: post.id)),
              )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 14, 10),
            child: Row(
              children: [
                GestureDetector(
                  onTap: author == null
                      ? null
                      : () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => ProfileScreen(profileId: author.id)),
                          ),
                  child: Avatar(
                    name: name,
                    typeName: type,
                    mediaId: author?.avatarMediaId ?? '',
                    shape: author?.style.avatarShape ?? 'circle',
                    accentColor: authorAccent,
                    showOnline: author?.isOnline ?? false,
                    size: 42,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: author == null
                        ? null
                        : () => Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => ProfileScreen(profileId: author.id)),
                            ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                  color: p.text,
                                ),
                              ),
                            ),
                            if ((author?.badge ?? '').isNotEmpty) ...[
                              const SizedBox(width: 6),
                              Text(
                                '· ${author!.badge}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: ProfileFonts.mono(11, color: readableAccent),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          metaParts.join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: p.textSubtle, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
                if (post.moodTag.isNotEmpty)
                  Text(
                    post.moodTag,
                    style: ProfileFonts.mono(10.5, color: readableAccent),
                  ),
              ],
            ),
          ),

          // Swipeable Photo / Visual Carousel (with Double-Tap Heart Burst!)
          if (post.mediaIds.isNotEmpty)
            GestureDetector(
              onDoubleTap: _doubleTapLike,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      height: 310,
                      child: post.mediaIds.length == 1
                          ? Y2kVisualFrame(
                              mediaId: post.mediaIds.first,
                              borderRadius: 16,
                              height: 310,
                            )
                          : PageView.builder(
                              itemCount: post.mediaIds.length,
                              onPageChanged: (idx) => setState(() => _slide = idx),
                              itemBuilder: (_, idx) => Y2kVisualFrame(
                                mediaId: post.mediaIds[idx],
                                borderRadius: 16,
                                height: 310,
                              ),
                            ),
                    ),
                    if (post.mediaIds.length > 1)
                      Positioned(
                        top: 10,
                        right: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.62),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${_slide + 1}/${post.mediaIds.length}',
                            style: ProfileFonts.mono(10.5, color: Colors.white),
                          ),
                        ),
                      ),
                    if (_showBurst)
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.4, end: 1.15),
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.elasticOut,
                        builder: (_, scale, child) => Transform.scale(scale: scale, child: child),
                        child: Icon(
                          Icons.favorite_rounded,
                          size: 86,
                          color: MozaicColors.orchid,
                          shadows: const [
                            Shadow(color: Colors.black54, blurRadius: 20),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),

          if (post.mediaIds.length > 1) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (int i = 0; i < post.mediaIds.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: i == _slide ? 18 : 6,
                    height: 6,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: i == _slide ? readableAccent : p.border,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
              ],
            ),
          ],

          // Attached Playable Spotify / MiniDisc Track
          if (post.track != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
              child: MusicPlayerCard(
                track: post.track!,
                compact: post.kind != 'song',
                accentOverride: authorAccent,
              ),
            ),

          // Caption / Styled MySpace Bulletin Body
          if (post.body.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Text(
                post.body,
                style: post.kind == 'bulletin'
                    ? ProfileFonts.body(
                        author?.style.bodyFont ?? 'plusJakarta',
                        16,
                        color: p.text,
                        weight: FontWeight.w600,
                        height: 1.48,
                      )
                    : TextStyle(fontSize: 15, height: 1.45, color: p.text),
              ),
            ),

          // Interactive Poll right inside the Feed
          if (post.pollOptions.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
              child: _PollWidget(post: post, accent: authorAccent),
            ),

          // Action Row (Like · Comment · Share DM · Bookmark)
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
            child: Row(
              children: [
                TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: liked ? MozaicColors.orchid : p.textMuted,
                    minimumSize: const Size(44, 40),
                  ),
                  onPressed: () => store.toggleLike(post.id),
                  icon: Icon(liked ? Icons.favorite_rounded : Icons.favorite_border_rounded, size: 20),
                  label: Text('${post.likedBy.length}', style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
                TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: p.textMuted,
                    minimumSize: const Size(44, 40),
                  ),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => PostScreen(postId: post.id)),
                  ),
                  icon: const Icon(Icons.chat_bubble_outline_rounded, size: 19),
                  label: Text('${post.comments.length}', style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
                IconButton(
                  tooltip: 'Share to DM',
                  color: p.textMuted,
                  onPressed: () => _openShareSheet(context),
                  icon: const Icon(Icons.send_rounded, size: 19),
                ),
                const Spacer(),
                IconButton(
                  tooltip: saved ? 'Remove from Saved' : 'Save to Moodboard',
                  color: saved ? readableAccent : p.textMuted,
                  onPressed: () => store.toggleSave(post.id),
                  icon: Icon(
                    saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                    size: 21,
                  ),
                ),
              ],
            ),
          ),

          // Inline comment preview (Instagram-style 1-line peek)
          if (widget.openOnTap && post.comments.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Builder(
                builder: (_) {
                  final first = post.comments.last;
                  final commenter = store.profileById(first.authorId)?.name ?? 'Someone';
                  return Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '$commenter  ',
                          style: TextStyle(fontWeight: FontWeight.w800, color: p.text, fontSize: 13),
                        ),
                        TextSpan(
                          text: first.body,
                          style: TextStyle(color: p.textMuted, fontSize: 13),
                        ),
                      ],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _PollWidget extends StatelessWidget {
  const _PollWidget({required this.post, required this.accent});

  final Post post;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final p = MozaicPalette.of(context);
    final myVote = store.me != null ? post.pollVotes[store.me!.id] : null;
    final total = post.pollVotes.length;
    final readable = MozaicColors.readableAccent(accent, isDark: p.isDark);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (post.pollQuestion.isNotEmpty) ...[
            Text(
              post.pollQuestion,
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: p.text),
            ),
            const SizedBox(height: 8),
          ],
          for (int i = 0; i < post.pollOptions.length; i++)
            Builder(
              builder: (_) {
                final count = post.pollVotes.values.where((v) => v == i).length;
                final pct = total == 0 ? 0.0 : count / total;
                final chosen = myVote == i;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => store.votePostPoll(post.id, i),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: Container(
                              color: p.isDark
                                  ? Colors.white.withValues(alpha: 0.05)
                                  : Colors.white.withValues(alpha: 0.8),
                            ),
                          ),
                          if (myVote != null)
                            Positioned.fill(
                              child: FractionallySizedBox(
                                alignment: Alignment.centerLeft,
                                widthFactor: pct.clamp(0.03, 1.0),
                                child: Container(
                                  color: accent.withValues(alpha: chosen ? 0.34 : 0.16),
                                ),
                              ),
                            ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: chosen ? readable : p.border,
                                width: chosen ? 1.5 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    post.pollOptions[i],
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: chosen ? FontWeight.w800 : FontWeight.w600,
                                      color: p.text,
                                    ),
                                  ),
                                ),
                                if (myVote != null)
                                  Text(
                                    '${(pct * 100).round()}%',
                                    style: ProfileFonts.mono(11.5, color: readable, weight: FontWeight.w700),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          Text(
            '$total ${total == 1 ? 'vote' : 'votes'}${myVote == null ? ' · Tap an option to vote' : ''}',
            style: TextStyle(fontSize: 11.5, color: p.textSubtle),
          ),
        ],
      ),
    );
  }
}
