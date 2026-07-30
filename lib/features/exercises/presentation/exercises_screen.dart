import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/content_layout.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../learning/data/learning_repository.dart';
import '../../progress/data/app_state_controller.dart';

class ExercisesScreen extends ConsumerStatefulWidget {
  const ExercisesScreen({super.key});

  @override
  ConsumerState<ExercisesScreen> createState() => _ExercisesScreenState();
}

class _ExercisesScreenState extends ConsumerState<ExercisesScreen> {
  String? _moduleId;

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(catalogProvider);
    final progress = ref.watch(appStateProvider);
    return ContentLayout(
      child: catalog.when(
        loading: () => const LoadingStateWidget(),
        error: (error, stack) =>
            const ErrorStateWidget(message: 'Exercices indisponibles.'),
        data: (data) {
          final exercises = _moduleId == null
              ? data.exercises
              : data.exercises
                    .where((exercise) => exercise.moduleId == _moduleId)
                    .toList();
          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 26, 20, 16),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pratique',
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${progress.completedExerciseIds.length} exercice(s) '
                        'réussi(s) · ${progress.completedExerciseIds.length * 10} XP',
                      ),
                      const SizedBox(height: 18),
                      DropdownButtonFormField<String?>(
                        initialValue: _moduleId,
                        decoration: const InputDecoration(
                          labelText: 'Filtrer par module',
                          prefixIcon: Icon(Icons.filter_list),
                        ),
                        items: [
                          const DropdownMenuItem(
                            value: null,
                            child: Text('Tous les modules'),
                          ),
                          ...data.modules.map(
                            (module) => DropdownMenuItem(
                              value: module.id,
                              child: Text(module.title),
                            ),
                          ),
                        ],
                        onChanged: (value) => setState(() => _moduleId = value),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                sliver: SliverList.separated(
                  itemCount: exercises.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final exercise = exercises[index];
                    final done = progress.completedExerciseIds.contains(
                      exercise.id,
                    );
                    return Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 10,
                        ),
                        onTap: () => context.push('/exercises/${exercise.id}'),
                        leading: CircleAvatar(
                          backgroundColor: done
                              ? Colors.green.withValues(alpha: .15)
                              : null,
                          child: Icon(
                            done ? Icons.check : Icons.code_rounded,
                            color: done ? Colors.green : null,
                          ),
                        ),
                        title: Text(
                          exercise.title,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          '${exercise.type.name} · '
                          '${data.moduleById(exercise.moduleId)?.title ?? ''}',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
