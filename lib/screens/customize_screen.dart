import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../data/app_store.dart';
import '../profile_theme.dart';
import '../theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/mozaic_buttons.dart';
import '../widgets/page_scaffold.dart';

/// Pick a theme, choose which blocks to show, and put them in your own order.
class CustomizeScreen extends StatefulWidget {
  const CustomizeScreen({super.key});

  @override
  State<CustomizeScreen> createState() => _CustomizeScreenState();
}

class _CustomizeScreenState extends State<CustomizeScreen> {
  late String _themeId;
  late List<String> _order;
  late Set<String> _enabled;
  late final List<TextEditingController> _favorites;
  late final TextEditingController _quote;

  @override
  void initState() {
    super.initState();
    final p = store.me!;
    _themeId = p.themeId;
    _enabled = {...p.blocks};
    _order = [
      ...p.blocks,
      ...blockLabels.keys.where((k) => !p.blocks.contains(k)),
    ];
    _favorites = [
      for (var i = 0; i < 3; i++)
        TextEditingController(text: i < p.favorites.length ? p.favorites[i] : ''),
    ];
    _quote = TextEditingController(text: p.quote);
  }

  @override
  void dispose() {
    for (final c in _favorites) {
      c.dispose();
    }
    _quote.dispose();
    super.dispose();
  }

  void _move(int index, int delta) {
    final target = index + delta;
    if (target < 0 || target >= _order.length) return;
    setState(() {
      final item = _order.removeAt(index);
      _order.insert(target, item);
    });
  }

  void _save() {
    store.updateCustomization(
      themeId: _themeId,
      blocks: _order.where((id) => _enabled.contains(id)).toList(),
      favorites: [
        for (final c in _favorites)
          if (c.text.trim().isNotEmpty) c.text.trim(),
      ],
      quote: _quote.text,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      title: 'Customize',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Theme', style: MozaicTheme.display(18)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [for (final t in profileThemes) _themeTile(t)],
          ),
          const SizedBox(height: 24),
          Text('Blocks', style: MozaicTheme.display(18)),
          const SizedBox(height: 4),
          const Text('Switch blocks on or off and move them up or down.',
              style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 10),
          for (var i = 0; i < _order.length; i++) _blockRow(i),
          const SizedBox(height: 20),
          Text('Favorites', style: MozaicTheme.display(18)),
          const SizedBox(height: 10),
          for (var i = 0; i < _favorites.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: TextField(
                controller: _favorites[i],
                inputFormatters: [LengthLimitingTextInputFormatter(60)],
                decoration: mozaicField('Favorite ${i + 1}', hint: 'For example: Song: ...'),
              ),
            ),
          const SizedBox(height: 10),
          Text('Quote', style: MozaicTheme.display(18)),
          const SizedBox(height: 10),
          TextField(
            controller: _quote,
            inputFormatters: [LengthLimitingTextInputFormatter(80)],
            decoration: mozaicField('Your quote', hint: 'Up to 80 characters'),
          ),
          const SizedBox(height: 24),
          PrimaryButton(label: 'Save', onPressed: _save),
        ],
      ),
    );
  }

  Widget _themeTile(ProfileTheme t) {
    final selected = t.id == _themeId;
    return GestureDetector(
      onTap: () => setState(() => _themeId = t.id),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: Colors.white.withValues(alpha: selected ? 0.18 : 0.06),
          border: Border.all(
            color: selected ? Colors.white : Colors.white.withValues(alpha: 0.25),
            width: selected ? 2 : 1.2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final c in t.glows)
              Container(
                width: 16,
                height: 16,
                margin: const EdgeInsets.only(right: 4),
                decoration: BoxDecoration(color: c, shape: BoxShape.circle),
              ),
            const SizedBox(width: 6),
            Text(t.name, style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }

  Widget _blockRow(int index) {
    final id = _order[index];
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Row(
          children: [
            Switch(
              value: _enabled.contains(id),
              onChanged: (on) => setState(() {
                if (on) {
                  _enabled.add(id);
                } else {
                  _enabled.remove(id);
                }
              }),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(blockLabels[id] ?? id,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            ),
            IconButton(
              onPressed: index == 0 ? null : () => _move(index, -1),
              icon: const Icon(Icons.arrow_upward),
              tooltip: 'Move up',
            ),
            IconButton(
              onPressed: index == _order.length - 1 ? null : () => _move(index, 1),
              icon: const Icon(Icons.arrow_downward),
              tooltip: 'Move down',
            ),
          ],
        ),
      ),
    );
  }
}
