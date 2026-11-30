import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import '../quiz/personality.dart';
import '../services/matching.dart';
import '../theme.dart';
import '../widgets/avatar.dart';
import '../widgets/glass_card.dart';
import '../widgets/tab_scaffold.dart';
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
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            itemCount: matches.length + 1,
            itemBuilder: (context, i) {
              if (i == 0) return _header();
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _MatchCard(match: matches[i - 1]),
              );
            },
          );
        },
      ),
    );
  }

  Widget _header() {
    Widget chip(String id, String label) {
      final selected = _filter == id;
      return ChoiceChip(
        label: Text(label),
        selected: selected,
        selectedColor: MozaicColors.lavender,
        backgroundColor: Colors.white.withValues(alpha: 0.08),
        labelStyle: TextStyle(
          color: selected ? MozaicColors.ink : Colors.white,
          fontWeight: FontWeight.w700,
        ),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
        showCheckmark: false,
        onSelected: (_) => setState(() => _filter = id),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Vibe Match', style: MozaicTheme.display(28)),
          const SizedBox(height: 4),
          const Text('People whose mosaic fits yours.', style: TextStyle(fontSize: 16)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              chip('all', 'Everyone'),
              chip('city', 'My city'),
              chip('interests', 'Shared interests'),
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
    final p = match.profile;
    final color = colorForType(p.typeName);
    final subtitle = [
      '@${p.username}',
      if (p.city.trim().isNotEmpty) p.city,
    ].join(' · ');

    return GlassCard(
      padding: const EdgeInsets.all(16),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => ProfileScreen(profileId: p.id)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Avatar(name: p.name, typeName: p.typeName, size: 48),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
                    Text(subtitle, style: const TextStyle(color: Colors.white70, fontSize: 13)),
                    Text(p.typeName, style: TextStyle(color: color, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: MozaicColors.mint,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${match.percent}%',
                  style: const TextStyle(color: MozaicColors.ink, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(match.reason, style: const TextStyle(fontSize: 15, height: 1.35)),
          if (p.interests.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final i in p.interests)
                  Chip(
                    label: Text(i),
                    visualDensity: VisualDensity.compact,
                    backgroundColor: Colors.white.withValues(alpha: 0.10),
                    side: BorderSide.none,
                  ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          Align(alignment: Alignment.centerRight, child: ConnectButton(profileId: p.id)),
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
    final status = store.connectionStatus(profileId);
    final incoming = store.hasIncomingRequestFrom(profileId);

    if (status == 'connected') {
      return FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: MozaicColors.mint,
          foregroundColor: MozaicColors.ink,
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => ChatScreen(profileId: profileId)),
        ),
        child: const Text('Message'),
      );
    }
    if (status == 'requested' && incoming) {
      return FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: MozaicColors.lavender,
          foregroundColor: MozaicColors.ink,
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
        onPressed: () => store.acceptRequest(profileId),
        child: const Text('Accept request'),
      );
    }
    if (status == 'requested') {
      return const OutlinedButton(
        onPressed: null,
        style: ButtonStyle(shape: WidgetStatePropertyAll(StadiumBorder())),
        child: Text('Requested'),
      );
    }
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        side: const BorderSide(color: Colors.white54),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
      onPressed: () {
        store.sendRequest(profileId);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Request sent!')),
        );
      },
      child: const Text('Connect'),
    );
  }
}
