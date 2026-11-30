import 'package:material_ui/material_ui.dart';

import 'data/app_store.dart';
import 'screens/auth_gate.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await store.init();
  runApp(const MozaicApp());
}

class MozaicApp extends StatelessWidget {
  const MozaicApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) => MaterialApp(
        title: 'Mozaic',
        debugShowCheckedModeBanner: false,
        theme: MozaicTheme.light,
        darkTheme: MozaicTheme.dark,
        themeMode: store.isDarkMode ? ThemeMode.dark : ThemeMode.light,
        home: const AuthGate(),
      ),
    );
  }
}
