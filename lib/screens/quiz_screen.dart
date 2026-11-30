import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../quiz/personality.dart';
import '../quiz/quiz_data.dart';
import '../theme.dart';
import '../widgets/aurora_background.dart';
import '../widgets/glass_card.dart';
import 'result_screen.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final Random _rng = Random();

  // Answers are shuffled for every question, so letters don't matter.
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
    await Future.delayed(const Duration(milliseconds: 280));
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
    // At most two tie-break questions, then a fixed order decides.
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
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _header(),
                    const SizedBox(height: 20),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        child: _inTieBreak ? _tieBreakView() : _questionView(),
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

  Widget _header() {
    final value = _inTieBreak ? 1.0 : (_index + 1) / quizQuestions.length;
    return Row(
      children: [
        IconButton(
          onPressed: _inTieBreak ? null : _back,
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: value,
              minHeight: 8,
              color: MozaicColors.lavender,
              backgroundColor: Colors.white.withValues(alpha: 0.12),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          _inTieBreak ? 'Last one' : '${_index + 1}/${quizQuestions.length}',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }

  Widget _questionView() {
    final question = quizQuestions[_index];
    final options = _options[_index];

    return Padding(
      key: ValueKey('question-$_index'),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            question.section,
            style: const TextStyle(
              color: MozaicColors.mint,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            question.prompt,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, height: 1.2),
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
                    style: const TextStyle(fontSize: 16, height: 1.3),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _tieBreakView() {
    return Padding(
      key: const ValueKey('tie-break'),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Almost there',
            style: TextStyle(
              color: MozaicColors.mint,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Which of these sounds most like you?',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, height: 1.2),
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
                  style: const TextStyle(fontSize: 16, height: 1.3),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
