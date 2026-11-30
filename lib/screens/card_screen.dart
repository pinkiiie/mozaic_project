import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../data/app_store.dart';
import '../widgets/mozaic_buttons.dart';
import '../widgets/mozaic_card_view.dart';
import '../widgets/page_scaffold.dart';

class CardScreen extends StatelessWidget {
  const CardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final me = store.me;
    return PageScaffold(
      title: 'My Mozaic Card',
      child: me == null
          ? const Text('Log in to see your card.')
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                MozaicCardView(profile: me),
                const SizedBox(height: 20),
                PrimaryButton(
                  label: 'Copy card text',
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(
                      text: "I'm ${me.typeName} on Mozaic! Find your vibe. @${me.username}",
                    ));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Card text copied!')),
                      );
                    }
                  },
                ),
                const SizedBox(height: 10),
                const Text(
                  'Sharing the card as an image comes with the final card designs.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white60, fontSize: 13),
                ),
              ],
            ),
    );
  }
}
