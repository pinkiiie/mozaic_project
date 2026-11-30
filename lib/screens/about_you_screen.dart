import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../data/app_store.dart';
import '../theme.dart';
import '../widgets/mozaic_buttons.dart';
import '../widgets/page_scaffold.dart';

const interestOptions = [
  'Music', 'Art', 'Photography', 'Fashion', 'Travel', 'Books', 'Film',
  'Nature', 'Design', 'Gaming', 'Dance', 'Journaling', 'Thrifting', 'Cooking',
];

/// Optional details. Used after sign-up and also to edit the profile later.
class AboutYouScreen extends StatefulWidget {
  const AboutYouScreen({super.key, this.isEdit = false});

  final bool isEdit;

  @override
  State<AboutYouScreen> createState() => _AboutYouScreenState();
}

class _AboutYouScreenState extends State<AboutYouScreen> {
  late final TextEditingController _name =
      TextEditingController(text: store.me?.displayName ?? '');
  late final TextEditingController _city = TextEditingController(text: store.me?.city ?? '');
  late final TextEditingController _bio = TextEditingController(text: store.me?.bio ?? '');
  late final Set<String> _interests = {...?store.me?.interests};

  @override
  void dispose() {
    _name.dispose();
    _city.dispose();
    _bio.dispose();
    super.dispose();
  }

  void _save() {
    store.updateDetails(
      displayName: _name.text,
      city: _city.text,
      bio: _bio.text,
      interests: _interests.toList(),
    );
    _leave();
  }

  void _leave() {
    if (widget.isEdit) {
      Navigator.of(context).pop();
    } else {
      // Back to the first screen: the auth gate now shows the app.
      Navigator.of(context).popUntil((r) => r.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      title: widget.isEdit ? 'Edit details' : 'About you',
      showBack: widget.isEdit,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!widget.isEdit)
            const Padding(
              padding: EdgeInsets.only(bottom: 20),
              child: Text(
                'Everything here is optional. The more you add, the better your Vibe Matches.',
                style: TextStyle(fontSize: 16, height: 1.4),
              ),
            ),
          TextField(controller: _name, decoration: mozaicField('Display name')),
          const SizedBox(height: 14),
          TextField(controller: _city, decoration: mozaicField('City')),
          const SizedBox(height: 14),
          TextField(
            controller: _bio,
            maxLines: 3,
            inputFormatters: [LengthLimitingTextInputFormatter(160)],
            decoration: mozaicField('Short bio', hint: 'Up to 160 characters'),
          ),
          const SizedBox(height: 20),
          const Text('Your interests (pick up to 5)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final interest in interestOptions)
                FilterChip(
                  label: Text(interest),
                  selected: _interests.contains(interest),
                  selectedColor: MozaicColors.mint,
                  checkmarkColor: MozaicColors.ink,
                  labelStyle: TextStyle(
                    color: _interests.contains(interest) ? MozaicColors.ink : Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                  backgroundColor: Colors.white.withValues(alpha: 0.08),
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
                  onSelected: (on) {
                    setState(() {
                      if (on) {
                        if (_interests.length < 5) _interests.add(interest);
                      } else {
                        _interests.remove(interest);
                      }
                    });
                  },
                ),
            ],
          ),
          const SizedBox(height: 24),
          PrimaryButton(label: widget.isEdit ? 'Save' : 'Save and continue', onPressed: _save),
          if (!widget.isEdit)
            TextButton(onPressed: _leave, child: const Text('Skip for now')),
        ],
      ),
    );
  }
}
