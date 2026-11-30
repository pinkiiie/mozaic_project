import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import '../data/models.dart';
import '../profile_theme.dart';
import '../quiz/personality.dart';
import '../theme.dart';
import '../widgets/avatar.dart';
import '../widgets/glass_card.dart';
import '../widgets/mosaic_tiles.dart';
import '../widgets/mozaic_buttons.dart';
import '../widgets/post_card.dart';
import '../widgets/tab_scaffold.dart';
import 'about_you_screen.dart';
import 'card_screen.dart';
import 'customize_screen.dart';
import 'match_tab.dart';

/// Someone else's profile (or your own), opened from the feed, matches or chats.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.profileId});

  final String profileId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ProfileView(
        profileId: profileId,
        isMe: store.me?.id == profileId,
        showBack: true,
      ),
    );
  }
}

/// The profile page itself: themed background, header and the blocks
/// the person chose to show.
class ProfileView extends StatelessWidget {
  const ProfileView({
    super.key,
    required this.profileId,
    required this.isMe,
    this.showBack = false,
  });

  final String profileId;
  final bool isMe;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final p = store.profileById(profileId);
        if (p == null) return const Center(child: Text('Profile not found.'));
        final theme = themeById(p.themeId);
        final posts = store.postsBy(p.id);

        return TabScaffold(
          glows: theme.glows,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              if (showBack)
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                  ),
                )
              else
                const SizedBox(height: 12),
              _header(p, theme),
              const SizedBox(height: 14),
              if (isMe) ..._myButtons(context) else Center(child: ConnectButton(profileId: p.id)),
              const SizedBox(height: 14),
              for (final id in p.blocks) ..._block(p, theme, id),
              Padding(
                padding: const EdgeInsets.only(left: 4, top: 6, bottom: 10),
                child: Text('Posts', style: MozaicTheme.display(20)),
              ),
              if (posts.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(8),
                  child: Text('No posts yet.'),
                ),
              for (final post in posts)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: PostCard(post: post),
                ),
              if (isMe) ..._footer(context),
            ],
          ),
        );
      },
    );
  }

  Widget _header(Profile p, ProfileTheme theme) {
    final subtitle = [
      '@${p.username}',
      if (p.city.trim().isNotEmpty) p.city,
    ].join(' · ');

    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Avatar(name: p.name, typeName: p.typeName, size: 84),
          const SizedBox(height: 12),
          Text(p.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 2),
          Text(subtitle, style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 16),
          ShaderMask(
            shaderCallback: (rect) => LinearGradient(
              colors: [theme.accent, MozaicColors.mint, MozaicColors.orchid],
            ).createShader(rect),
            child: Text(
              p.typeName,
              textAlign: TextAlign.center,
              style: MozaicTheme.display(32),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            descriptionForType(p.typeName),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, height: 1.4),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              for (final t in p.topTraits)
                Chip(
                  label: Text(t.label),
                  backgroundColor: t.color,
                  labelStyle: const TextStyle(color: MozaicColors.ink, fontWeight: FontWeight.w800),
                  side: BorderSide.none,
                ),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _myButtons(BuildContext context) {
    return [
      PrimaryButton(
        label: 'Edit details',
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const AboutYouScreen(isEdit: true)),
        ),
      ),
      const SizedBox(height: 10),
      SecondaryButton(
        label: 'Customize my profile',
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const CustomizeScreen()),
        ),
      ),
      const SizedBox(height: 10),
      SecondaryButton(
        label: 'My Mozaic Card',
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const CardScreen()),
        ),
      ),
    ];
  }

  Widget _blockCard(String title, Widget child) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: MozaicTheme.display(18)),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }

  List<Widget> _block(Profile p, ProfileTheme theme, String id) {
    switch (id) {
      case 'about':
        if (p.bio.trim().isEmpty && !isMe) return [];
        return [
          _blockCard(
            'About',
            Text(
              p.bio.trim().isEmpty ? 'Add a short bio in Edit details.' : p.bio,
              style: const TextStyle(fontSize: 16, height: 1.4),
            ),
          ),
        ];
      case 'mosaic':
        return [
          _blockCard(
            'Mosaic',
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MosaicTiles(scores: p.scores, size: 30),
                const SizedBox(height: 10),
                const Text('Each tile is one answer from the quiz.',
                    style: TextStyle(color: Colors.white70, fontSize: 14)),
              ],
            ),
          ),
        ];
      case 'interests':
        if (p.interests.isEmpty && !isMe) return [];
        return [
          _blockCard(
            'Interests',
            p.interests.isEmpty
                ? const Text('Pick your interests in Edit details.')
                : Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final i in p.interests)
                        Chip(
                          label: Text(i),
                          backgroundColor: theme.accent,
                          labelStyle: const TextStyle(
                              color: MozaicColors.ink, fontWeight: FontWeight.w800),
                          side: BorderSide.none,
                        ),
                    ],
                  ),
          ),
        ];
      case 'favorites':
        if (p.favorites.isEmpty && !isMe) return [];
        return [
          _blockCard(
            'Favorites',
            p.favorites.isEmpty
                ? const Text('Add your favorites in Customize.')
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final f in p.favorites)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text('• $f', style: const TextStyle(fontSize: 16, height: 1.35)),
                        ),
                    ],
                  ),
          ),
        ];
      case 'quote':
        if (p.quote.trim().isEmpty && !isMe) return [];
        return [
          _blockCard(
            'Quote',
            Text(
              p.quote.trim().isEmpty ? 'Add a quote in Customize.' : '"${p.quote}"',
              style: const TextStyle(fontSize: 18, fontStyle: FontStyle.italic, height: 1.4),
            ),
          ),
        ];
    }
    return [];
  }

  List<Widget> _footer(BuildContext context) {
    return [
      const SizedBox(height: 12),
      SecondaryButton(label: 'Log out', onPressed: store.logOut),
      TextButton(
        onPressed: () => _confirmReset(context),
        child: const Text('Reset demo data'),
      ),
    ];
  }

  Future<void> _confirmReset(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset demo data?'),
        content: const Text(
          'This brings back the original demo profiles and removes any accounts '
          'you created in this browser.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Reset')),
        ],
      ),
    );
    if (ok == true) store.resetDemoData();
  }
}
