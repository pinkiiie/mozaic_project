import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import '../quiz/personality.dart';
import '../theme.dart';
import '../widgets/mozaic_buttons.dart';
import '../widgets/page_scaffold.dart';
import 'about_you_screen.dart';

/// Step after the quiz: create the account and save the Personality Type.
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key, required this.scores});

  final Map<Trait, int> scores;

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _username = TextEditingController();
  final _birthYear = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _username.dispose();
    _birthYear.dispose();
    super.dispose();
  }

  String? _validate() {
    final email = _email.text.trim();
    final username = _username.text.trim();
    final year = int.tryParse(_birthYear.text.trim());
    if (!email.contains('@') || !email.contains('.')) return 'Please enter a valid email.';
    if (_password.text.length < 8) return 'Your password needs at least 8 characters.';
    if (!RegExp(r'^[a-z0-9_.]{3,20}$').hasMatch(username)) {
      return 'Username: 3-20 characters, lowercase letters, numbers, . or _ only.';
    }
    if (year == null || year < 1920) return 'Please enter your birth year (for example 2002).';
    if (DateTime.now().year - year < 18) return 'Mozaic is for people aged 18 and over.';
    return null;
  }

  void _submit() {
    final problem = _validate();
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    final error = store.signUp(
      email: _email.text,
      password: _password.text,
      username: _username.text.trim(),
      birthYear: int.parse(_birthYear.text.trim()),
      scores: widget.scores,
    );
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const AboutYouScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pal = MozaicPalette.of(context);
    return PageScaffold(
      title: 'Save your card',
      showThemeToggle: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Create your account to keep your Personality Type and customize your profile space.',
            style: TextStyle(fontSize: 15.5, height: 1.4, color: pal.textMuted),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: mozaicField(context, 'Email'),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _password,
            obscureText: true,
            decoration: mozaicField(context, 'Password', hint: 'At least 8 characters'),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _username,
            decoration: mozaicField(context, 'Username', hint: 'lowercase, for example nova.exe'),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _birthYear,
            keyboardType: TextInputType.number,
            decoration: mozaicField(context, 'Birth year', hint: 'Mozaic is for 18+'),
          ),
          if (_error != null) ...[
            const SizedBox(height: 14),
            Text(_error!, style: const TextStyle(color: MozaicColors.orchid, fontSize: 15)),
          ],
          const SizedBox(height: 24),
          PrimaryButton(label: 'Create my account', onPressed: _submit),
          const SizedBox(height: 10),
          Text(
            'Saved locally on this device via SharedPreferences.',
            textAlign: TextAlign.center,
            style: TextStyle(color: pal.textMuted, fontSize: 12.5),
          ),
        ],
      ),
    );
  }
}
