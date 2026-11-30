import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import '../quiz/personality.dart';
import '../theme.dart';
import '../widgets/avatar.dart';
import '../widgets/tab_scaffold.dart';
import 'profile_screen.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.profileId});

  final String profileId;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    store.sendMessage(widget.profileId, _controller.text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: TabScaffold(
        child: ListenableBuilder(
          listenable: store,
          builder: (context, _) {
            final other = store.profileById(widget.profileId);
            if (other == null) return const Center(child: Text('Chat not found.'));
            final messages = store.messagesWith(other.id);

            if (store.unreadFrom(other.id) > 0) {
              WidgetsBinding.instance.addPostFrameCallback((_) => store.markRead(other.id));
            }

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 4, 16, 8),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => ProfileScreen(profileId: other.id)),
                        ),
                        child: Row(
                          children: [
                            Avatar(name: other.name, typeName: other.typeName, size: 40),
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(other.name,
                                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
                                Text(other.typeName,
                                    style: TextStyle(
                                        color: colorForType(other.typeName), fontSize: 13)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: messages.isEmpty
                      ? Center(child: Text('Say hi to ${other.name}!'))
                      : ListView.builder(
                          reverse: true,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          itemCount: messages.length,
                          itemBuilder: (context, i) {
                            final m = messages[messages.length - 1 - i];
                            final mine = m.fromId == store.me?.id;
                            return Align(
                              alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                              child: Container(
                                constraints: const BoxConstraints(maxWidth: 320),
                                margin: const EdgeInsets.symmetric(vertical: 4),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                decoration: BoxDecoration(
                                  color: mine
                                      ? MozaicColors.lavender
                                      : Colors.white.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: Text(
                                  m.body,
                                  style: TextStyle(
                                    color: mine ? MozaicColors.ink : Colors.white,
                                    fontSize: 16,
                                    height: 1.3,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          onSubmitted: (_) => _send(),
                          decoration: mozaicField('Write a message'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      IconButton.filled(
                        style: IconButton.styleFrom(
                          backgroundColor: MozaicColors.lavender,
                          foregroundColor: MozaicColors.ink,
                        ),
                        onPressed: _send,
                        icon: const Icon(Icons.send_rounded),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
