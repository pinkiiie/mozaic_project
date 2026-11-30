import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../data/app_store.dart';
import '../services/photo_upload.dart';
import '../theme.dart';
import '../widgets/avatar.dart';
import '../widgets/mozaic_buttons.dart';
import '../widgets/page_scaffold.dart';

const interestOptions = [
  'Synth Pop', 'Digicams', 'Y2K Design', 'Vinyl', '35mm Film', 'Thrifting',
  'Hyperpop', 'Indie Games', 'Poetry', 'Architecture', 'Matcha', 'Night Drives',
  'Journaling', 'Fashion', 'Modular Synths', 'Photography',
];

/// Edit identity details, upload profile picture, pronouns, status, badge, and freeform interests.
class AboutYouScreen extends StatefulWidget {
  const AboutYouScreen({super.key, this.isEdit = false});

  final bool isEdit;

  @override
  State<AboutYouScreen> createState() => _AboutYouScreenState();
}

class _AboutYouScreenState extends State<AboutYouScreen> {
  late final TextEditingController _name =
      TextEditingController(text: store.me?.displayName ?? '');
  late final TextEditingController _pronouns =
      TextEditingController(text: store.me?.pronouns ?? '');
  late final TextEditingController _city = TextEditingController(text: store.me?.city ?? '');
  late final TextEditingController _badge = TextEditingController(text: store.me?.badge ?? '');
  late final TextEditingController _status =
      TextEditingController(text: store.me?.statusLine ?? '');
  late final TextEditingController _bio = TextEditingController(text: store.me?.bio ?? '');
  final TextEditingController _customTag = TextEditingController();

  late String _avatarMediaId = store.me?.avatarMediaId ?? '';
  late final List<String> _interests = List<String>.of(store.me?.interests ?? []);
  bool _uploading = false;

  @override
  void dispose() {
    _name.dispose();
    _pronouns.dispose();
    _city.dispose();
    _badge.dispose();
    _status.dispose();
    _bio.dispose();
    _customTag.dispose();
    super.dispose();
  }

  Future<void> _uploadPhoto() async {
    setState(() => _uploading = true);
    final id = await pickUserPhotoAsMediaId();
    if (!mounted) return;
    setState(() {
      _uploading = false;
      if (id != null) _avatarMediaId = id;
    });
  }

  void _addCustomInterest() {
    final tag = _customTag.text.trim();
    if (tag.isEmpty || _interests.length >= 8) return;
    if (!_interests.any((e) => e.toLowerCase() == tag.toLowerCase())) {
      setState(() => _interests.add(tag));
    }
    _customTag.clear();
  }

  void _save() {
    store.updateDetails(
      displayName: _name.text,
      pronouns: _pronouns.text,
      city: _city.text,
      bio: _bio.text,
      statusLine: _status.text,
      badge: _badge.text,
      avatarMediaId: _avatarMediaId,
      interests: _interests,
    );
    _leave();
  }

  void _leave() {
    if (widget.isEdit) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).popUntil((r) => r.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pal = MozaicPalette.of(context);
    final me = store.me;

    return PageScaffold(
      title: widget.isEdit ? 'Edit profile details' : 'About you',
      showBack: widget.isEdit,
      showThemeToggle: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Profile picture uploader
          Row(
            children: [
              Avatar(
                name: _name.text.isEmpty ? (me?.name ?? 'You') : _name.text,
                typeName: me?.typeName ?? '',
                mediaId: _avatarMediaId,
                shape: me?.style.avatarShape ?? 'starRing',
                accentColor: me?.style.accent,
                size: 72,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Profile Picture',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: pal.text),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Upload a photo from your camera roll or device.',
                      style: TextStyle(fontSize: 12.5, color: pal.textMuted),
                    ),
                    const SizedBox(height: 8),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: pal.accent,
                        foregroundColor: MozaicColors.contrastOn(pal.accent),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      ),
                      onPressed: _uploading ? null : _uploadPhoto,
                      icon: Icon(_uploading ? Icons.hourglass_top_rounded : Icons.upload_rounded, size: 16),
                      label: Text(_uploading ? 'Uploading...' : 'Upload Profile Picture'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          TextField(controller: _name, decoration: mozaicField(context, 'Display name')),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _pronouns,
                  decoration: mozaicField(context, 'Pronouns', hint: 'she/they'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _city,
                  decoration: mozaicField(context, 'City'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _badge,
            decoration: mozaicField(context, 'Custom Y2K Flair Badge', hint: 'e.g. chrome archivist'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _status,
            decoration: mozaicField(context, 'Live Status Line', hint: 'e.g. burning a fresh mixtape'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _bio,
            maxLines: 3,
            inputFormatters: [LengthLimitingTextInputFormatter(220)],
            decoration: mozaicField(context, 'Bio / Manifesto', hint: 'Up to 220 characters'),
          ),
          const SizedBox(height: 20),

          Text(
            'Your Tags & Interests (${_interests.length}/8)',
            style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: pal.text),
          ),
          const SizedBox(height: 8),
          // Custom freeform tag input
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _customTag,
                  onSubmitted: (_) => _addCustomInterest(),
                  decoration: mozaicField(context, 'Add any custom tag...', hint: 'e.g. Dreamcast'),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                style: IconButton.styleFrom(
                  backgroundColor: pal.accent,
                  foregroundColor: MozaicColors.contrastOn(pal.accent),
                ),
                onPressed: _addCustomInterest,
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final interest in {..._interests, ...interestOptions})
                FilterChip(
                  label: Text(interest),
                  selected: _interests.contains(interest),
                  selectedColor: MozaicColors.mint,
                  checkmarkColor: MozaicColors.ink,
                  labelStyle: TextStyle(
                    color: _interests.contains(interest) ? MozaicColors.ink : pal.text,
                    fontWeight: FontWeight.w700,
                  ),
                  backgroundColor: pal.isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : Colors.black.withValues(alpha: 0.05),
                  side: BorderSide(color: pal.border),
                  onSelected: (on) {
                    setState(() {
                      if (on) {
                        if (_interests.length < 8) _interests.add(interest);
                      } else {
                        _interests.remove(interest);
                      }
                    });
                  },
                ),
            ],
          ),
          const SizedBox(height: 24),
          PrimaryButton(label: widget.isEdit ? 'Save details' : 'Save and enter Mozaic', onPressed: _save),
          if (!widget.isEdit)
            TextButton(onPressed: _leave, child: const Text('Skip for now')),
        ],
      ),
    );
  }
}
