import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import '../theme.dart';
import 'feed_tab.dart';
import 'match_tab.dart';
import 'messages_tab.dart';
import 'profile_tab.dart';

/// Main app shell: Feed, Vibe Match, Messages, and customizable MySpace Profile.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final p = MozaicPalette.of(context);
    final wide = MediaQuery.of(context).size.width >= 900;

    final body = IndexedStack(
      index: _tab,
      children: const [FeedTab(), MatchTab(), MessagesTab(), ProfileTab()],
    );

    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            ListenableBuilder(
              listenable: store,
              builder: (context, _) {
                final unread = store.unreadCount;
                final reqs = store.incomingRequests.length;
                return Container(
                  width: 84,
                  decoration: BoxDecoration(
                    color: p.navBg,
                    border: Border(right: BorderSide(color: p.border, width: 1)),
                  ),
                  child: SafeArea(
                    child: NavigationRail(
                      backgroundColor: Colors.transparent,
                      selectedIndex: _tab,
                      labelType: NavigationRailLabelType.all,
                      indicatorColor: p.accent.withValues(alpha: 0.24),
                      selectedIconTheme: IconThemeData(color: p.accent, size: 24),
                      unselectedIconTheme: IconThemeData(color: p.textMuted, size: 22),
                      selectedLabelTextStyle: TextStyle(
                        color: p.accent,
                        fontWeight: FontWeight.w800,
                        fontSize: 11,
                      ),
                      unselectedLabelTextStyle: TextStyle(
                        color: p.textMuted,
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                      onDestinationSelected: (i) => setState(() => _tab = i),
                      destinations: [
                        const NavigationRailDestination(
                          icon: Icon(Icons.auto_awesome_mosaic_outlined),
                          selectedIcon: Icon(Icons.auto_awesome_mosaic_rounded),
                          label: Text('Feed'),
                        ),
                        const NavigationRailDestination(
                          icon: Icon(Icons.blur_circular_outlined),
                          selectedIcon: Icon(Icons.blur_circular_rounded),
                          label: Text('Match'),
                        ),
                        NavigationRailDestination(
                          icon: Badge(
                            isLabelVisible: unread + reqs > 0,
                            label: Text('${unread + reqs}'),
                            child: const Icon(Icons.chat_bubble_outline_rounded),
                          ),
                          selectedIcon: Badge(
                            isLabelVisible: unread + reqs > 0,
                            label: Text('${unread + reqs}'),
                            child: const Icon(Icons.chat_bubble_rounded),
                          ),
                          label: const Text('DMs'),
                        ),
                        const NavigationRailDestination(
                          icon: Icon(Icons.person_outline_rounded),
                          selectedIcon: Icon(Icons.person_rounded),
                          label: Text('Space'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            Expanded(child: body),
          ],
        ),
      );
    }

    return Scaffold(
      body: body,
      bottomNavigationBar: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final unread = store.unreadCount + store.incomingRequests.length;
          return ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(
                decoration: BoxDecoration(
                  color: p.navBg,
                  border: Border(top: BorderSide(color: p.border, width: 1)),
                ),
                child: NavigationBar(
                  height: 66,
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  indicatorColor: p.accent.withValues(alpha: p.isDark ? 0.25 : 0.16),
                  selectedIndex: _tab,
                  onDestinationSelected: (i) => setState(() => _tab = i),
                  destinations: [
                    NavigationDestination(
                      icon: Icon(Icons.auto_awesome_mosaic_outlined, color: p.textMuted),
                      selectedIcon: Icon(Icons.auto_awesome_mosaic_rounded, color: p.accent),
                      label: 'Feed',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.blur_circular_outlined, color: p.textMuted),
                      selectedIcon: Icon(Icons.blur_circular_rounded, color: p.accent),
                      label: 'Match',
                    ),
                    NavigationDestination(
                      icon: Badge(
                        isLabelVisible: unread > 0,
                        backgroundColor: MozaicColors.orchid,
                        textColor: Colors.white,
                        label: Text('$unread'),
                        child: Icon(Icons.chat_bubble_outline_rounded, color: p.textMuted),
                      ),
                      selectedIcon: Badge(
                        isLabelVisible: unread > 0,
                        backgroundColor: MozaicColors.orchid,
                        textColor: Colors.white,
                        label: Text('$unread'),
                        child: Icon(Icons.chat_bubble_rounded, color: p.accent),
                      ),
                      label: 'Messages',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.person_outline_rounded, color: p.textMuted),
                      selectedIcon: Icon(Icons.person_rounded, color: p.accent),
                      label: 'My Space',
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
