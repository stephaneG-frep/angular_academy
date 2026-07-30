import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/content_layout.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../learning/data/learning_repository.dart';
import '../../progress/data/app_state_controller.dart';

class CourseDetailScreen extends ConsumerWidget {
  const CourseDetailScreen({required this.moduleId, super.key});

  final String moduleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(catalogProvider);
    final progress = ref.watch(appStateProvider);
    return catalog.when(
      loading: () => const ContentLayout(child: LoadingStateWidget()),
      error: (error, stack) => const ContentLayout(
        child: ErrorStateWidget(message: 'Module indisponible.'),
      ),
      data: (data) {
        final module = data.moduleById(moduleId);
        if (module == null) {
          return const ContentLayout(
            title: 'Module introuvable',
            child: EmptyStateWidget(
              title: 'Ce module n’existe pas',
              message: 'Revenez au parcours pour choisir un autre module.',
            ),
          );
        }
        final done = module.lessons
            .where((lesson) => progress.completedLessonIds.contains(lesson.id))
            .length;
        return ContentLayout(
          title: module.title,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(module.color), const Color(0xFF6A1B9A)],
                  ),
                  borderRadius: BorderRadius.circular(28),
                ),
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'MODULE ${module.order}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      module.title,
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      module.description,
                      style: const TextStyle(color: Colors.white),
                    ),
                    const SizedBox(height: 18),
                    LinearProgressIndicator(
                      value: done / module.lessons.length,
                      color: Colors.white,
                      backgroundColor: Colors.white24,
                      minHeight: 8,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$done leçon${done > 1 ? 's' : ''} terminée${done > 1 ? 's' : ''}',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              Text(
                'Leçons',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              ...module.lessons.map(
                (lesson) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      onTap: () => context.push('/lessons/${lesson.id}'),
                      leading: CircleAvatar(
                        child: progress.completedLessonIds.contains(lesson.id)
                            ? const Icon(Icons.check)
                            : Text('${lesson.order}'),
                      ),
                      title: Text(
                        lesson.title,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 5),
                        child: Text(
                          '${lesson.estimatedMinutes} min · ${lesson.difficulty}',
                        ),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: () => context.push('/quizzes/$moduleId'),
                icon: const Icon(Icons.quiz_outlined),
                label: Text(
                  progress.quizScores.containsKey(moduleId)
                      ? 'Refaire le quiz · meilleur score '
                            '${progress.quizScores[moduleId]} %'
                      : 'Passer le quiz du module',
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
