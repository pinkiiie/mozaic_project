import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import '../theme.dart';
import '../widgets/mozaic_buttons.dart';
import '../widgets/page_scaffold.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    final error = store.logIn(_email.text, _password.text);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    // Back to the first screen: the auth gate now shows the app.
    Navigator.of(context).popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      title: 'Welcome back',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: mozaicField('Email'),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _password,
            obscureText: true,
            onSubmitted: (_) => _submit(),
            decoration: mozaicField('Password'),
          ),
          if (_error != null) ...[
            const SizedBox(height: 14),
            Text(_error!, style: const TextStyle(color: MozaicColors.orchid, fontSize: 15)),
          ],
          const SizedBox(height: 24),
          PrimaryButton(label: 'Log in', onPressed: _submit),
          const SizedBox(height: 10),
          TextButton(
            onPressed: () {
              store.enterDemo();
              Navigator.of(context).popUntil((r) => r.isFirst);
            },
            child: const Text('Or try the demo'),
          ),
        ],
      ),
    );
  }
}
