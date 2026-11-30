import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import 'profile_screen.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final me = store.me;
        if (me == null) return const SizedBox.shrink();
        return ProfileView(profileId: me.id, isMe: true);
      },
    );
  }
}
