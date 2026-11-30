import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import '../theme.dart';
import 'feed_tab.dart';
import 'match_tab.dart';
import 'messages_tab.dart';
import 'profile_tab.dart';

/// The app after login: Feed, Vibe Match, Messages and Profile.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: const [FeedTab(), MatchTab(), MessagesTab(), ProfileTab()],
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final unread = store.unreadCount;
          return NavigationBar(
            backgroundColor: MozaicColors.ink,
            indicatorColor: MozaicColors.lavender,
            selectedIndex: _tab,
            onDestinationSelected: (i) => setState(() => _tab = i),
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home, color: MozaicColors.ink),
                label: 'Feed',
              ),
              const NavigationDestination(
                icon: Icon(Icons.auto_awesome_outlined),
                selectedIcon: Icon(Icons.auto_awesome, color: MozaicColors.ink),
                label: 'Vibe Match',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: unread > 0,
                  label: Text('$unread'),
                  child: const Icon(Icons.chat_bubble_outline),
                ),
                selectedIcon: Badge(
                  isLabelVisible: unread > 0,
                  label: Text('$unread'),
                  child: const Icon(Icons.chat_bubble, color: MozaicColors.ink),
                ),
                label: 'Messages',
              ),
              const NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person, color: MozaicColors.ink),
                label: 'Profile',
              ),
            ],
          );
        },
      ),
    );
  }
}
