import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/content_layout.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../../core/widgets/xp_celebration.dart';
import '../../learning/data/learning_repository.dart';
import '../../progress/data/app_state_controller.dart';

class ProjectDetailScreen extends ConsumerWidget {
  const ProjectDetailScreen({required this.projectId, super.key});

  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(catalogProvider);
    final progress = ref.watch(appStateProvider);
    return catalog.when(
      loading: () => const ContentLayout(child: LoadingStateWidget()),
      error: (error, stack) => const ContentLayout(
        child: ErrorStateWidget(message: 'Projet indisponible.'),
      ),
      data: (data) {
        final matches = data.projects.where(
          (project) => project.id == projectId,
        );
        if (matches.isEmpty) {
          return const ContentLayout(
            child: EmptyStateWidget(
              title: 'Projet introuvable',
              message: 'Revenez à la liste des projets.',
            ),
          );
        }
        final project = matches.first;
        final done = progress.completedProjectIds.contains(project.id);
        final completedSteps =
            progress.completedProjectStepIds[project.id] ?? const <String>{};
        final allStepsDone = completedSteps.length == project.steps.length;
        return ContentLayout(
          title: project.title,
          actions: [
            IconButton(
              tooltip: 'Ajouter aux favoris',
              onPressed: () => ref
                  .read(appStateProvider.notifier)
                  .toggleFavorite(project.id),
              icon: Icon(
                progress.favoriteIds.contains(project.id)
                    ? Icons.bookmark
                    : Icons.bookmark_outline,
              ),
            ),
          ],
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Wrap(
                spacing: 8,
                children: [
                  Chip(label: Text(project.difficulty)),
                  Chip(label: Text('${project.minutes} min')),
                  Chip(label: Text('${project.xp} XP')),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                project.description,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 18),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Résultat attendu',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      Text(project.expectedResult),
                      const SizedBox(height: 16),
                      Text(
                        'Prérequis',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: project.prerequisites
                            .map((item) => Chip(label: Text(item)))
                            .toList(),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Plan de réalisation',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Text('${completedSteps.length}/${project.steps.length}'),
                ],
              ),
              const SizedBox(height: 12),
              ...project.steps.indexed.map((entry) {
                final stepId = '${project.id}:${entry.$1}';
                final checked = completedSteps.contains(stepId);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: CheckboxListTile(
                      value: checked,
                      onChanged: done
                          ? null
                          : (_) => ref
                                .read(appStateProvider.notifier)
                                .toggleProjectStep(
                                  project.id,
                                  entry.$1,
                                  '${project.title} · ${entry.$2}',
                                ),
                      secondary: CircleAvatar(
                        child: checked
                            ? const Icon(Icons.check)
                            : Text('${entry.$1 + 1}'),
                      ),
                      title: Text(entry.$2),
                      controlAffinity: ListTileControlAffinity.trailing,
                    ),
                  ),
                );
              }),
              Card(
                child: ExpansionTile(
                  leading: const Icon(Icons.folder_outlined),
                  title: const Text('Fichiers conseillés'),
                  childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  children: project.files
                      .map(
                        (file) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text('• $file'),
                        ),
                      )
                      .toList(),
                ),
              ),
              const SizedBox(height: 10),
              Card(
                child: ExpansionTile(
                  leading: const Icon(Icons.lightbulb_outline),
                  title: const Text('Indices progressifs'),
                  childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  children: project.hints.indexed
                      .map(
                        (hint) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Text('${hint.$1 + 1}. ${hint.$2}'),
                        ),
                      )
                      .toList(),
                ),
              ),
              const SizedBox(height: 10),
              Card(
                child: ExpansionTile(
                  leading: const Icon(Icons.fact_check_outlined),
                  title: const Text('Approche de la solution'),
                  subtitle: const Text('À consulter après avoir essayé'),
                  childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  children: [Text(project.solution)],
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: done || !allStepsDone
                    ? null
                    : () {
                        ref
                            .read(appStateProvider.notifier)
                            .completeProject(
                              project.id,
                              xp: project.xp,
                              title: project.title,
                            );
                        showXpCelebration(
                          context,
                          xp: project.xp,
                          label: 'Projet terminé',
                          animated: progress.animationsEnabled,
                          sound: progress.soundsEnabled,
                        );
                      },
                icon: Icon(done ? Icons.check : Icons.flag_outlined),
                label: Text(
                  done
                      ? 'Projet terminé'
                      : allStepsDone
                      ? 'Valider le projet'
                      : 'Terminez la checklist',
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
