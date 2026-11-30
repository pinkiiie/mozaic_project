import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'aurora_background.dart';
import 'y2k_visuals.dart';

/// Standard scrollable page with Y2K backdrop, back arrow, display title, and optional actions.
class PageScaffold extends StatelessWidget {
  const PageScaffold({
    super.key,
    required this.title,
    required this.child,
    this.showBack = true,
    this.showThemeToggle = false,
    this.actions,
    this.maxWidth = 580,
  });

  final String title;
  final Widget child;
  final bool showBack;
  final bool showThemeToggle;
  final List<Widget>? actions;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final p = MozaicPalette.of(context);
    return Scaffold(
      body: AuroraBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        if (showBack)
                          IconButton(
                            onPressed: () => Navigator.of(context).maybePop(),
                            icon: Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: p.text),
                          )
                        else
                          const SizedBox(height: 44),
                        const Spacer(),
                        if (actions != null) ...actions!,
                        if (showThemeToggle) const ThemeModeButton(compact: true),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(title, style: MozaicTheme.display(26, context: context)),
                    const SizedBox(height: 18),
                    child,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
