import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import '../data/models.dart';
import '../quiz/personality.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/avatar.dart';
import '../widgets/glass_card.dart';
import '../widgets/tab_scaffold.dart';
import 'chat_screen.dart';
import 'profile_screen.dart';

class MessagesTab extends StatelessWidget {
  const MessagesTab({super.key});

  @override
  Widget build(BuildContext context) {
    return TabScaffold(
      child: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final requests = store.incomingRequests;
          final people = store.connectedPeople;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 12),
                child: Text('Messages', style: MozaicTheme.display(28)),
              ),
              if (requests.isNotEmpty) ...[
                const Padding(
                  padding: EdgeInsets.only(left: 4, bottom: 8),
                  child: Text('Requests',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: MozaicColors.mint)),
                ),
                for (final r in requests)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _RequestCard(profile: r),
                  ),
                const SizedBox(height: 8),
              ],
              const Padding(
                padding: EdgeInsets.only(left: 4, bottom: 8),
                child: Text('Chats',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: MozaicColors.mint)),
              ),
              if (people.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No chats yet. Connect with someone in Vibe Match to start talking.'),
                ),
              for (final p in people)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _ChatTile(profile: p),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(14),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => ProfileScreen(profileId: profile.id)),
      ),
      child: Row(
        children: [
          Avatar(name: profile.name, typeName: profile.typeName, size: 46),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(profile.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                Text(
                  'wants to connect · ${profile.typeName}',
                  style: TextStyle(color: colorForType(profile.typeName), fontSize: 13),
                ),
              ],
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: MozaicColors.lavender,
              foregroundColor: MozaicColors.ink,
              shape: const StadiumBorder(),
              textStyle: const TextStyle(fontWeight: FontWeight.w800),
            ),
            onPressed: () => store.acceptRequest(profile.id),
            child: const Text('Accept'),
          ),
          const SizedBox(width: 6),
          IconButton(
            onPressed: () => store.declineRequest(profile.id),
            icon: const Icon(Icons.close),
            tooltip: 'Decline',
          ),
        ],
      ),
    );
  }
}

class _ChatTile extends StatelessWidget {
  const _ChatTile({required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context) {
    final last = store.lastMessageWith(profile.id);
    final unread = store.unreadFrom(profile.id);
    final preview = last == null
        ? 'Say hello!'
        : (last.fromId == store.me?.id ? 'You: ${last.body}' : last.body);

    return GlassCard(
      padding: const EdgeInsets.all(14),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => ChatScreen(profileId: profile.id)),
      ),
      child: Row(
        children: [
          Avatar(name: profile.name, typeName: profile.typeName, size: 46),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(profile.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                const SizedBox(height: 2),
                Text(
                  preview,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: unread > 0 ? Colors.white : Colors.white70,
                    fontWeight: unread > 0 ? FontWeight.w700 : FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (last != null)
                Text(timeAgo(last.createdAt),
                    style: const TextStyle(color: Colors.white60, fontSize: 12)),
              if (unread > 0)
                Container(
                  margin: const EdgeInsets.only(top: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: MozaicColors.mint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text('$unread',
                      style: const TextStyle(
                          color: MozaicColors.ink, fontWeight: FontWeight.w800, fontSize: 12)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
