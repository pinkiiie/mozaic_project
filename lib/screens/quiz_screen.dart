import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../quiz/personality.dart';
import '../quiz/quiz_data.dart';
import '../theme.dart';
import '../widgets/aurora_background.dart';
import '../widgets/glass_card.dart';
import '../widgets/y2k_visuals.dart';
import 'result_screen.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final Random _rng = Random();

  late final List<List<Answer>> _options = [
    for (final q in quizQuestions) (List<Answer>.of(q.answers)..shuffle(_rng)),
  ];

  final List<Trait?> _picked = List<Trait?>.filled(quizQuestions.length, null);
  final Map<Trait, int> _bonus = {for (final t in Trait.values) t: 0};

  int _index = 0;
  int _tieRounds = 0;
  bool _locked = false;
  List<Trait> _tieOptions = [];

  bool get _inTieBreak => _tieOptions.isNotEmpty;

  Map<Trait, int> get _scores {
    final scores = {for (final t in Trait.values) t: 0};
    for (final p in _picked) {
      if (p != null) scores[p] = scores[p]! + 1;
    }
    for (final t in Trait.values) {
      scores[t] = scores[t]! + _bonus[t]!;
    }
    return scores;
  }

  Future<void> _pick(Trait trait) async {
    if (_locked) return;
    setState(() {
      _picked[_index] = trait;
      _locked = true;
    });
    await Future.delayed(const Duration(milliseconds: 260));
    if (!mounted) return;

    if (_index < quizQuestions.length - 1) {
      setState(() {
        _index++;
        _locked = false;
      });
    } else {
      _finishOrTieBreak();
    }
  }

  void _finishOrTieBreak() {
    final tied = _tieRounds < 2 ? tiedTraits(_scores) : <Trait>[];
    if (tied.isEmpty) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => ResultScreen(scores: _scores)),
      );
    } else {
      setState(() {
        _tieOptions = List<Trait>.of(tied)..shuffle(_rng);
        _locked = false;
      });
    }
  }

  void _pickTieBreak(Trait trait) {
    _bonus[trait] = _bonus[trait]! + 1;
    _tieRounds++;
    setState(() => _tieOptions = []);
    _finishOrTieBreak();
  }

  void _back() {
    if (_inTieBreak) return;
    if (_index == 0) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _index--;
      _picked[_index] = null;
      _locked = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AuroraBackground(
        pattern: 'grid',
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _header(context),
                    const SizedBox(height: 20),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 240),
                        child: _inTieBreak ? _tieBreakView(context) : _questionView(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    final pal = MozaicPalette.of(context);
    final value = _inTieBreak ? 1.0 : (_index + 1) / quizQuestions.length;
    return Row(
      children: [
        IconButton(
          onPressed: _inTieBreak ? null : _back,
          icon: Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: pal.text),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: value,
              minHeight: 8,
              color: pal.accent,
              backgroundColor: pal.border,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          _inTieBreak ? 'Final' : '${_index + 1}/${quizQuestions.length}',
          style: ProfileFonts.mono(12.5, color: pal.text, weight: FontWeight.w800),
        ),
        const SizedBox(width: 8),
        const ThemeModeButton(compact: true),
      ],
    );
  }

  Widget _questionView(BuildContext context) {
    final pal = MozaicPalette.of(context);
    final question = quizQuestions[_index];
    final options = _options[_index];

    return Padding(
      key: ValueKey('question-$_index'),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            question.section.toUpperCase(),
            style: ProfileFonts.mono(12, color: MozaicColors.readableAccent(MozaicColors.mint, isDark: pal.isDark), weight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            question.prompt,
            style: MozaicTheme.display(24, context: context),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: ListView.separated(
              itemCount: options.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final answer = options[i];
                return GlassCard(
                  highlighted: _picked[_index] == answer.trait,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                  onTap: () => _pick(answer.trait),
                  child: Text(
                    answer.text,
                    style: TextStyle(fontSize: 15.5, height: 1.35, color: pal.text),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _tieBreakView(BuildContext context) {
    final pal = MozaicPalette.of(context);
    return Padding(
      key: const ValueKey('tie-break'),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'ALMOST THERE',
            style: ProfileFonts.mono(12, color: MozaicColors.readableAccent(MozaicColors.mint, isDark: pal.isDark), weight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            'Which of these sounds most like you?',
            style: MozaicTheme.display(24, context: context),
          ),
          const SizedBox(height: 20),
          for (final trait in _tieOptions)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: GlassCard(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                onTap: () => _pickTieBreak(trait),
                child: Text(
                  trait.tieBreakText,
                  style: TextStyle(fontSize: 15.5, height: 1.35, color: pal.text),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
