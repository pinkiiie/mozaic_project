import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import '../data/models.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/avatar.dart';
import '../widgets/glass_card.dart';
import '../widgets/tab_scaffold.dart';
import '../widgets/y2k_visuals.dart';
import 'chat_screen.dart';
import 'profile_screen.dart';

/// Instagram DM x Y2K MSN Messenger Inbox:
/// - Search conversations & people
/// - Active Now / Live Vibe Notes horizontal strip
/// - Filter tabs: All / Unread / Requests
/// - Rich last-message previews (Spotify drops, voice notes, stickers, photos, nudges)
class MessagesTab extends StatefulWidget {
  const MessagesTab({super.key});

  @override
  State<MessagesTab> createState() => _MessagesTabState();
}

class _MessagesTabState extends State<MessagesTab> {
  final _searchCtrl = TextEditingController();
  String _filter = 'all'; // all | unread | requests

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openChat(Profile p) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChatScreen(otherId: p.id)));
  }

  @override
  Widget build(BuildContext context) {
    return TabScaffold(
      child: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final pal = MozaicPalette.of(context);
          final query = _searchCtrl.text.trim().toLowerCase();
          final requests = store.incomingRequests;
          final people = store.connectedPeople;

          final filteredPeople = people.where((p) {
            if (_filter == 'unread' && store.unreadFrom(p.id) == 0) return false;
            if (query.isEmpty) return true;
            final last = store.lastMessageWith(p.id)?.inboxPreview ?? '';
            return p.name.toLowerCase().contains(query) ||
                p.username.toLowerCase().contains(query) ||
                last.toLowerCase().contains(query);
          }).toList();

          final activeStrip = [
            ...store.others.where((p) => p.isOnline || p.vibeNote != null),
          ].take(10).toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            children: [
              // Top header
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Messages', style: MozaicTheme.display(26, context: context)),
                        const SizedBox(height: 2),
                        Text(
                          'Y2K Messenger · DMs, Tracks & Vibe Pings',
                          style: ProfileFonts.mono(11, color: pal.textMuted),
                        ),
                      ],
                    ),
                  ),
                  const ThemeModeButton(compact: true),
                ],
              ),
              const SizedBox(height: 14),

              // Search bar
              TextField(
                controller: _searchCtrl,
                onChanged: (_) => setState(() {}),
                decoration: mozaicField(
                  context,
                  'Search chats, @handles, or messages',
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                ),
              ),
              const SizedBox(height: 14),

              // Active Now / Vibe Notes strip
              if (activeStrip.isNotEmpty) ...[
                SizedBox(
                  height: 102,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: activeStrip.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (_, i) {
                      final person = activeStrip[i];
                      final note = person.vibeNote?.text ?? person.statusLine;
                      return GestureDetector(
                        onTap: () => _openChat(person),
                        child: SizedBox(
                          width: 78,
                          child: Column(
                            children: [
                              Stack(
                                clipBehavior: Clip.none,
                                alignment: Alignment.topCenter,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(top: 14),
                                    child: Avatar(
                                      name: person.name,
                                      typeName: person.typeName,
                                      mediaId: person.avatarMediaId,
                                      size: 54,
                                      accentColor: person.style.accent,
                                      shape: person.style.avatarShape,
                                      showOnline: person.isOnline,
                                    ),
                                  ),
                                  if (note.trim().isNotEmpty)
                                    Positioned(
                                      top: 0,
                                      child: Container(
                                        constraints: const BoxConstraints(maxWidth: 78),
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: pal.surfaceElevated,
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(
                                            color: person.style.accent.withValues(alpha: 0.6),
                                            width: 1,
                                          ),
                                        ),
                                        child: Text(
                                          note,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: pal.text),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                person.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: pal.text),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
              ],

              // Inbox Filter Bar
              Row(
                children: [
                  _FilterTab(
                    label: 'All (${people.length})',
                    active: _filter == 'all',
                    onTap: () => setState(() => _filter = 'all'),
                  ),
                  const SizedBox(width: 8),
                  _FilterTab(
                    label: 'Unread (${store.unreadCount})',
                    active: _filter == 'unread',
                    onTap: () => setState(() => _filter = 'unread'),
                  ),
                  const SizedBox(width: 8),
                  _FilterTab(
                    label: 'Requests (${requests.length})',
                    active: _filter == 'requests',
                    onTap: () => setState(() => _filter = 'requests'),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Incoming Connection Requests Section
              if ((_filter == 'all' || _filter == 'requests') && requests.isNotEmpty) ...[
                Text(
                  'VIBE REQUESTS',
                  style: ProfileFonts.mono(11, color: pal.accent, weight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                for (final r in requests) ...[
                  GlassCard(
                    cardStyle: 'chrome',
                    accentColor: r.style.accent,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => ProfileScreen(profileId: r.id)),
                          ),
                          child: Avatar(
                            name: r.name,
                            typeName: r.typeName,
                            mediaId: r.avatarMediaId,
                            size: 46,
                            accentColor: r.style.accent,
                            shape: r.style.avatarShape,
                            showOnline: r.isOnline,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(r.name, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: pal.text)),
                              Text(
                                '${r.typeName} · wants to enter your orbit',
                                style: TextStyle(fontSize: 12.5, color: pal.textMuted),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () => store.declineRequest(r.id),
                          child: Text('Ignore', style: TextStyle(color: pal.textMuted)),
                        ),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: r.style.accent,
                            foregroundColor: MozaicColors.contrastOn(r.style.accent),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            minimumSize: Size.zero,
                          ),
                          onPressed: () => store.acceptRequest(r.id),
                          child: const Text('Accept', style: TextStyle(fontWeight: FontWeight.w800)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 8),
              ],

              // Conversations List
              if (_filter != 'requests') ...[
                if (filteredPeople.isEmpty)
                  GlassCard(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Column(
                        children: [
                          Icon(Icons.forum_outlined, size: 34, color: pal.textMuted),
                          const SizedBox(height: 8),
                          Text(
                            _filter == 'unread'
                                ? 'All caught up — zero unread messages.'
                                : 'No conversations match your search yet.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: pal.textMuted, fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  for (final person in filteredPeople) ...[
                    _ConversationTile(person: person, onTap: () => _openChat(person)),
                    const SizedBox(height: 10),
                  ],
              ] else if (requests.isEmpty)
                GlassCard(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      'No pending vibe requests right now. Head to Match to connect with new spaces!',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: pal.textMuted, fontSize: 14),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _FilterTab extends StatelessWidget {
  const _FilterTab({required this.label, required this.active, required this.onTap});

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = MozaicPalette.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: active
              ? p.accent.withValues(alpha: p.isDark ? 0.24 : 0.16)
              : (p.isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.04)),
          border: Border.all(color: active ? p.accent : p.border, width: active ? 1.4 : 1),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: active ? FontWeight.w800 : FontWeight.w600,
            color: active ? p.text : p.textMuted,
          ),
        ),
      ),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  const _ConversationTile({required this.person, required this.onTap});

  final Profile person;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pal = MozaicPalette.of(context);
    final last = store.lastMessageWith(person.id);
    final unread = store.unreadFrom(person.id);
    final typing = store.isTyping(person.id);
    final accent = person.style.accent;
    final readable = MozaicColors.readableAccent(accent, isDark: pal.isDark);

    return GlassCard(
      cardStyle: 'chrome',
      accentColor: unread > 0 ? accent : null,
      padding: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Avatar(
                name: person.name,
                typeName: person.typeName,
                mediaId: person.avatarMediaId,
                size: 52,
                accentColor: accent,
                shape: person.style.avatarShape,
                showOnline: person.isOnline,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            person.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: unread > 0 ? FontWeight.w900 : FontWeight.w700,
                              fontSize: 15.5,
                              color: pal.text,
                            ),
                          ),
                        ),
                        if (last != null)
                          Text(
                            timeAgo(last.createdAt),
                            style: ProfileFonts.mono(10.5, color: unread > 0 ? readable : pal.textSubtle),
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            typing
                                ? 'typing...'
                                : (last == null
                                    ? 'Connected · drop a track or say hi'
                                    : '${last.fromId == store.me?.id ? 'You: ' : ''}${last.inboxPreview}'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: unread > 0 || typing ? FontWeight.w700 : FontWeight.w500,
                              color: typing
                                  ? readable
                                  : (unread > 0 ? pal.text : pal.textMuted),
                            ),
                          ),
                        ),
                        if (unread > 0) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                            decoration: BoxDecoration(
                              color: accent,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '$unread',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                color: MozaicColors.contrastOn(accent),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
