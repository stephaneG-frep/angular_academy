import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/code_block_widget.dart';
import '../../../core/widgets/content_layout.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../../core/widgets/xp_celebration.dart';
import '../../learning/data/learning_repository.dart';
import '../../learning/domain/learning_models.dart';
import '../../progress/data/app_state_controller.dart';
import '../exercise_validator.dart';

class ExerciseScreen extends ConsumerStatefulWidget {
  const ExerciseScreen({required this.exerciseId, super.key});

  final String exerciseId;

  @override
  ConsumerState<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends ConsumerState<ExerciseScreen> {
  /// La solution n'est révélée qu'après plusieurs essais : l'afficher dès la
  /// première erreur permettait de la recopier pour gagner l'XP.
  static const _attemptsBeforeSolution = 3;

  final _controller = TextEditingController();
  String? _selected;
  bool? _correct;
  bool _showHint = false;
  int _attempts = 0;
  List<String> _orderedLines = [];
  List<String>? _choiceOptions;
  final Map<String, String> _selectedMatches = {};

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _verify(Exercise exercise) {
    final valid = switch (exercise.type) {
      ExerciseType.orderLines =>
        _orderedLines.join('\n').trim() == exercise.answers.first.trim(),
      ExerciseType.matching => exercise.matches.entries.every(
        (entry) => _selectedMatches[entry.key] == entry.value,
      ),
      ExerciseType.code ||
      ExerciseType.findError ||
      ExerciseType.miniChallenge => const ExerciseValidator().validate(
        input: _controller.text,
        acceptedAnswers: exercise.answers,
        requiredKeywords: exercise.keywords,
      ),
      _ => const ExerciseValidator().validate(
        input: _selected ?? '',
        acceptedAnswers: exercise.answers,
        requiredKeywords: exercise.keywords,
      ),
    };
    setState(() {
      _attempts++;
      _correct = valid;
    });
    if (valid) {
      final progress = ref.read(appStateProvider);
      final isNew = !progress.completedExerciseIds.contains(exercise.id);
      ref
          .read(appStateProvider.notifier)
          .completeExercise(exercise.id, title: exercise.title);
      if (isNew) {
        showXpCelebration(
          context,
          xp: 10,
          label: 'Exercice réussi',
          animated: progress.animationsEnabled,
          sound: progress.soundsEnabled,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(catalogProvider);
    return catalog.when(
      loading: () => const ContentLayout(child: LoadingStateWidget()),
      error: (error, stack) => const ContentLayout(
        child: ErrorStateWidget(message: 'Exercice indisponible.'),
      ),
      data: (data) {
        final exercise = data.exerciseById(widget.exerciseId);
        if (exercise == null) {
          return const ContentLayout(
            title: 'Exercice introuvable',
            child: EmptyStateWidget(
              title: 'Aucun exercice',
              message: 'Cet identifiant ne correspond à aucun contenu.',
            ),
          );
        }
        if (exercise.type == ExerciseType.orderLines && _orderedLines.isEmpty) {
          _orderedLines = [...exercise.options];
        }
        // Mélangé une seule fois : la bonne réponse ne doit pas être
        // systématiquement en tête. « Vrai / Faux » garde son ordre naturel.
        _choiceOptions ??= exercise.type == ExerciseType.multipleChoice
            ? ([...exercise.options]..shuffle())
            : exercise.options;
        return ContentLayout(
          title: exercise.title,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Wrap(
                spacing: 8,
                children: [
                  Chip(label: Text(_typeLabel(exercise.type))),
                  const Chip(
                    avatar: Icon(Icons.bolt, size: 18),
                    label: Text('10 XP'),
                  ),
                  Chip(label: Text('Tentatives : $_attempts')),
                ],
              ),
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Consigne',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        exercise.prompt,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              _answerArea(exercise),
              const SizedBox(height: 14),
              Row(
                children: [
                  TextButton.icon(
                    onPressed: () => setState(() => _showHint = !_showHint),
                    icon: const Icon(Icons.lightbulb_outline),
                    label: const Text('Voir un indice'),
                  ),
                  const Spacer(),
                  FilledButton.icon(
                    onPressed: _correct == true
                        ? null
                        : () => _verify(exercise),
                    icon: const Icon(Icons.check),
                    label: const Text('Vérifier'),
                  ),
                ],
              ),
              if (_showHint)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Card(
                    color: Theme.of(context).colorScheme.secondaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text('Indice : ${exercise.hint}'),
                    ),
                  ),
                ),
              if (_correct != null) ...[
                const SizedBox(height: 18),
                Card(
                  color: _correct!
                      ? Colors.green.withValues(alpha: .12)
                      : Theme.of(context).colorScheme.errorContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              _correct! ? Icons.check_circle : Icons.cancel,
                              color: _correct! ? Colors.green : null,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              _correct!
                                  ? 'Bonne réponse · +10 XP'
                                  : 'Pas encore',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(exercise.explanation),
                        if (!_correct! &&
                            _attempts >= _attemptsBeforeSolution) ...[
                          const SizedBox(height: 8),
                          Text('Solution : ${exercise.answers.first}'),
                        ] else if (!_correct!) ...[
                          const SizedBox(height: 8),
                          Text(
                            'Solution affichée après '
                            '$_attemptsBeforeSolution essais '
                            '(${_attemptsBeforeSolution - _attempts} restant'
                            '${_attemptsBeforeSolution - _attempts > 1 ? 's' : ''}).',
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _answerArea(Exercise exercise) {
    switch (exercise.type) {
      case ExerciseType.code:
      case ExerciseType.miniChallenge:
        return _codeField(
          exercise.type == ExerciseType.miniChallenge
              ? 'Votre proposition complète'
              : 'Votre code',
        );
      case ExerciseType.findError:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (exercise.options.isNotEmpty)
              CodeBlockWidget(
                code: exercise.options.first,
                language: 'typescript',
                title: 'Code à analyser',
              ),
            const SizedBox(height: 14),
            _codeField('Erreur et correction'),
          ],
        );
      case ExerciseType.orderLines:
        return ReorderableListView.builder(
          shrinkWrap: true,
          primary: false,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          itemCount: _orderedLines.length,
          onReorderItem: (oldIndex, newIndex) {
            if (_correct == true) return;
            setState(() {
              final item = _orderedLines.removeAt(oldIndex);
              _orderedLines.insert(newIndex, item);
            });
          },
          itemBuilder: (context, index) => Card(
            key: ValueKey(_orderedLines[index]),
            child: ListTile(
              leading: CircleAvatar(child: Text('${index + 1}')),
              title: Text(
                _orderedLines[index],
                style: const TextStyle(fontFamily: 'monospace'),
              ),
              trailing: ReorderableDragStartListener(
                index: index,
                child: const Icon(Icons.drag_handle),
              ),
            ),
          ),
        );
      case ExerciseType.matching:
        final definitions = exercise.matches.values.toSet().toList();
        return Column(
          children: exercise.matches.keys.map((notion) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: DropdownButtonFormField<String>(
                initialValue: _selectedMatches[notion],
                decoration: InputDecoration(labelText: notion),
                items: definitions
                    .map(
                      (definition) => DropdownMenuItem(
                        value: definition,
                        child: Text(
                          definition,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: _correct == true
                    ? null
                    : (value) => setState(() {
                        if (value != null) _selectedMatches[notion] = value;
                      }),
              ),
            );
          }).toList(),
        );
      case ExerciseType.multipleChoice:
      case ExerciseType.trueFalse:
        return RadioGroup<String>(
          groupValue: _selected,
          onChanged: (value) {
            if (_correct != true) setState(() => _selected = value);
          },
          child: Column(
            children: (_choiceOptions ?? exercise.options)
                .map(
                  (option) => Card(
                    child: RadioListTile<String>(
                      value: option,
                      enabled: _correct != true,
                      title: Text(option),
                    ),
                  ),
                )
                .toList(),
          ),
        );
    }
  }

  Widget _codeField(String label) => TextField(
    controller: _controller,
    minLines: 5,
    maxLines: 12,
    autocorrect: false,
    style: const TextStyle(fontFamily: 'monospace'),
    decoration: InputDecoration(
      labelText: label,
      alignLabelWithHint: true,
      hintText: 'Écrivez votre réponse ici…',
    ),
  );

  String _typeLabel(ExerciseType type) => switch (type) {
    ExerciseType.multipleChoice => 'Choix multiple',
    ExerciseType.code => 'Code à compléter',
    ExerciseType.trueFalse => 'Vrai ou faux',
    ExerciseType.orderLines => 'Lignes à ordonner',
    ExerciseType.findError => 'Trouver l’erreur',
    ExerciseType.matching => 'Associer',
    ExerciseType.miniChallenge => 'Mini-défi',
  };
}
