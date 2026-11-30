import 'package:material_ui/material_ui.dart';

import 'data/app_store.dart';
import 'screens/welcome_screen.dart';
import 'theme.dart';

void main() => runApp(const PreviewApp());

class PreviewApp extends StatelessWidget {
  const PreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) => MaterialApp(
        title: 'Mozaic preview',
        debugShowCheckedModeBanner: false,
        theme: MozaicTheme.light,
        darkTheme: MozaicTheme.dark,
        themeMode: store.isDarkMode ? ThemeMode.dark : ThemeMode.light,
        home: const WelcomeScreen(),
      ),
    );
  }
}
