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
    return MaterialApp(
      title: 'Mozaic',
      debugShowCheckedModeBanner: false,
      theme: MozaicTheme.dark,
      home: const AuthGate(),
    );
  }
}
