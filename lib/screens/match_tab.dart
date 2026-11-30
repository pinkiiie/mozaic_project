import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import '../services/matching.dart';
import '../theme.dart';
import '../widgets/avatar.dart';
import '../widgets/glass_card.dart';
import '../widgets/tab_scaffold.dart';
import '../widgets/y2k_visuals.dart';
import 'chat_screen.dart';
import 'profile_screen.dart';

class MatchTab extends StatefulWidget {
  const MatchTab({super.key});

  @override
  State<MatchTab> createState() => _MatchTabState();
}

class _MatchTabState extends State<MatchTab> {
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    return TabScaffold(
      child: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final me = store.me;
          if (me == null) return const SizedBox.shrink();

          var matches = rankMatches(me, store.others);
          if (_filter == 'city') matches = matches.where((m) => m.sameCity).toList();
          if (_filter == 'interests') {
            matches = matches.where((m) => m.sharedInterests.isNotEmpty).toList();
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            itemCount: matches.length + 1,
            itemBuilder: (context, i) {
              if (i == 0) return _header(context);
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _MatchCard(match: matches[i - 1]),
              );
            },
          );
        },
      ),
    );
  }

  Widget _header(BuildContext context) {
    final pal = MozaicPalette.of(context);
    Widget filterBtn(String id, String label) {
      final selected = _filter == id;
      return GestureDetector(
        onTap: () => setState(() => _filter = id),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: selected
                ? pal.accent
                : (pal.isDark ? Colors.white.withValues(alpha: 0.07) : Colors.white.withValues(alpha: 0.85)),
            border: Border.all(color: selected ? pal.accent : pal.border, width: 1.1),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? MozaicColors.contrastOn(pal.accent) : pal.text,
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 14, left: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Vibe Match', style: MozaicTheme.display(26, context: context)),
                    const SizedBox(height: 2),
                    Text(
                      'People whose custom space & mosaic orbit yours.',
                      style: TextStyle(fontSize: 14, color: pal.textMuted),
                    ),
                  ],
                ),
              ),
              const ThemeModeButton(compact: true),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              filterBtn('all', 'Everyone'),
              filterBtn('city', 'My city'),
              filterBtn('interests', 'Shared interests'),
            ],
          ),
        ],
      ),
    );
  }
}

class _MatchCard extends StatelessWidget {
  const _MatchCard({required this.match});

  final MatchResult match;

  @override
  Widget build(BuildContext context) {
    final pal = MozaicPalette.of(context);
    final p = match.profile;
    final accent = p.style.accent;
    final readable = MozaicColors.readableAccent(accent, isDark: pal.isDark);
    final subtitle = [
      '@${p.username}',
      if (p.city.trim().isNotEmpty) p.city,
    ].join(' · ');

    return GlassCard(
      cardStyle: p.style.cardStyle,
      accentColor: accent,
      windowTitle: '${p.username.toUpperCase()} · ${match.percent}% MATCH',
      padding: const EdgeInsets.all(16),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => ProfileScreen(profileId: p.id)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Avatar(
                name: p.name,
                typeName: p.typeName,
                mediaId: p.avatarMediaId,
                shape: p.style.avatarShape,
                accentColor: accent,
                showOnline: p.isOnline,
                size: 52,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.name,
                      style: ProfileFonts.display(p.style.displayFont, 18, color: pal.text),
                    ),
                    Text(subtitle, style: TextStyle(color: pal.textMuted, fontSize: 12.5)),
                    Text(
                      p.typeName,
                      style: TextStyle(color: readable, fontWeight: FontWeight.w800, fontSize: 12.5),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [accent, p.style.secondary]),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '${match.percent}%',
                  style: TextStyle(
                    color: MozaicColors.contrastOn(accent),
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          if (p.anthem != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: accent.withValues(alpha: pal.isDark ? 0.14 : 0.10),
                border: Border.all(color: accent.withValues(alpha: 0.35)),
              ),
              child: Row(
                children: [
                  Icon(Icons.album_rounded, size: 15, color: readable),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Spinning: ${p.anthem!.title} — ${p.anthem!.artist}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ProfileFonts.mono(11, color: pal.text, weight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
          Text(match.reason, style: TextStyle(fontSize: 14.5, height: 1.38, color: pal.text)),
          if (p.interests.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final i in p.interests.take(5))
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: pal.isDark
                          ? Colors.white.withValues(alpha: 0.08)
                          : Colors.black.withValues(alpha: 0.05),
                      border: Border.all(color: pal.border),
                    ),
                    child: Text(i, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: pal.text)),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: pal.textMuted),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => ProfileScreen(profileId: p.id)),
                ),
                icon: const Icon(Icons.open_in_new_rounded, size: 16),
                label: const Text('Visit Space'),
              ),
              ConnectButton(profileId: p.id),
            ],
          ),
        ],
      ),
    );
  }
}

/// Connect / Requested / Accept / Message, depending on the connection status.
class ConnectButton extends StatelessWidget {
  const ConnectButton({super.key, required this.profileId});

  final String profileId;

  @override
  Widget build(BuildContext context) {
    final pal = MozaicPalette.of(context);
    final status = store.connectionStatus(profileId);
    final incoming = store.hasIncomingRequestFrom(profileId);

    if (status == 'connected') {
      return FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: MozaicColors.mint,
          foregroundColor: MozaicColors.ink,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => ChatScreen(otherId: profileId)),
        ),
        icon: const Icon(Icons.chat_bubble_outline_rounded, size: 16),
        label: const Text('Message'),
      );
    }
    if (status == 'requested' && incoming) {
      return FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: pal.accent,
          foregroundColor: MozaicColors.contrastOn(pal.accent),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
        onPressed: () => store.acceptRequest(profileId),
        child: const Text('Accept request'),
      );
    }
    if (status == 'requested') {
      return OutlinedButton(
        onPressed: null,
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        child: const Text('Requested'),
      );
    }
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        foregroundColor: pal.text,
        side: BorderSide(color: pal.borderStrong),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontWeight: FontWeight.w800),
      ),
      onPressed: () {
        store.sendRequest(profileId);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vibe request sent!')),
        );
      },
      child: const Text('Connect'),
    );
  }
}
