import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/content_layout.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../learning/data/learning_repository.dart';
import '../../learning/domain/learning_models.dart';
import '../../progress/data/app_state_controller.dart';

class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({required this.moduleId, super.key});

  final String moduleId;

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  List<QuizQuestion>? _questions;
  int _index = 0;
  int _correctCount = 0;
  int? _selected;
  bool _validated = false;
  bool _finished = false;
  bool _saved = false;

  void _validate() {
    if (_selected == null) return;
    setState(() {
      _validated = true;
      if (_selected == _questions![_index].correctIndex) _correctCount++;
    });
  }

  void _next() {
    if (_index == _questions!.length - 1) {
      setState(() => _finished = true);
      return;
    }
    setState(() {
      _index++;
      _selected = null;
      _validated = false;
    });
  }

  void _restart() {
    setState(() {
      _questions = _shuffle(_questions!);
      _index = 0;
      _correctCount = 0;
      _selected = null;
      _validated = false;
      _finished = false;
      _saved = false;
    });
  }

  /// Mélange l'ordre des questions et celui des options de chacune.
  static List<QuizQuestion> _shuffle(List<QuizQuestion> questions) =>
      [for (final question in questions) question.withShuffledOptions()]
        ..shuffle();

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(catalogProvider);
    return catalog.when(
      loading: () => const ContentLayout(child: LoadingStateWidget()),
      error: (error, stack) => const ContentLayout(
        child: ErrorStateWidget(message: 'Quiz indisponible.'),
      ),
      data: (data) {
        final source = data.quizzes[widget.moduleId];
        if (source == null || source.isEmpty) {
          return const ContentLayout(
            title: 'Quiz',
            child: EmptyStateWidget(
              title: 'Aucune question',
              message: 'Le quiz de ce module sera bientôt disponible.',
            ),
          );
        }
        _questions ??= _shuffle(source);
        final score = (_correctCount / _questions!.length * 100).round();
        if (_finished && !_saved) {
          _saved = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            ref
                .read(appStateProvider.notifier)
                .saveQuizScore(
                  widget.moduleId,
                  score,
                  title: 'Quiz du module · $score %',
                );
          });
        }
        if (_finished) return _result(context, score);

        final question = _questions![_index];
        return ContentLayout(
          title: 'Quiz du module',
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                children: [
                  Expanded(
                    child: LinearProgressIndicator(
                      value: (_index + 1) / _questions!.length,
                      minHeight: 9,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Text('${_index + 1}/${_questions!.length}'),
                ],
              ),
              const SizedBox(height: 28),
              Text(
                question.question,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 22),
              RadioGroup<int>(
                groupValue: _selected,
                onChanged: (value) {
                  if (!_validated) setState(() => _selected = value);
                },
                child: Column(
                  children: List.generate(question.options.length, (index) {
                    final correct = index == question.correctIndex;
                    final selected = index == _selected;
                    Color? color;
                    if (_validated && correct) {
                      color = Colors.green.withValues(alpha: .14);
                    } else if (_validated && selected && !correct) {
                      color = Theme.of(context).colorScheme.errorContainer;
                    }
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Card(
                        color: color,
                        child: RadioListTile<int>(
                          value: index,
                          enabled: !_validated,
                          title: Text(question.options[index]),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              if (_validated) ...[
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Text(question.explanation),
                  ),
                ),
              ],
              const SizedBox(height: 18),
              FilledButton(
                onPressed: _validated
                    ? _next
                    : _selected == null
                    ? null
                    : _validate,
                child: Text(
                  _validated
                      ? _index == _questions!.length - 1
                            ? 'Voir mon résultat'
                            : 'Question suivante'
                      : 'Valider ma réponse',
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _result(BuildContext context, int score) {
    final (title, message, icon) = switch (score) {
      < 50 => (
        'Module à revoir',
        'Relisez les leçons puis réessayez.',
        Icons.replay_rounded,
      ),
      < 70 => (
        'Niveau moyen',
        'Les bases sont là. Encore un petit effort !',
        Icons.trending_up,
      ),
      < 90 => (
        'Module validé',
        'Très bon travail, vous maîtrisez l’essentiel.',
        Icons.check_circle,
      ),
      _ => (
        'Maîtrise excellente',
        'Performance remarquable · bonus de 30 XP !',
        Icons.workspace_premium,
      ),
    };
    return ContentLayout(
      title: 'Résultat',
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Icon(
                      icon,
                      size: 72,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: 18),
                    Text(
                      '$score %',
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      title,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    Text(message, textAlign: TextAlign.center),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _restart,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Recommencer'),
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
}
