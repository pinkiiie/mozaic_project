import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../data/app_store.dart';
import '../theme.dart';
import '../widgets/mozaic_buttons.dart';
import '../widgets/mozaic_card_view.dart';
import '../widgets/page_scaffold.dart';

class CardScreen extends StatelessWidget {
  const CardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pal = MozaicPalette.of(context);
    final me = store.me;
    return PageScaffold(
      title: 'My Mozaic Card',
      showThemeToggle: true,
      child: me == null
          ? Text('Log in to see your card.', style: TextStyle(color: pal.textMuted))
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                MozaicCardView(profile: me),
                const SizedBox(height: 20),
                PrimaryButton(
                  label: 'Copy card invite',
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(
                      text: "I'm ${me.typeName} on Mozaic! Check out my custom space: @${me.username}",
                    ));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Card invite copied to clipboard!')),
                      );
                    }
                  },
                ),
                const SizedBox(height: 10),
                Text(
                  'Your holographic card updates live whenever you customize your palette, fonts, or avatar.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: pal.textMuted, fontSize: 13),
                ),
              ],
            ),
    );
  }
}
