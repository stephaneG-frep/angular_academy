import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/code_block_widget.dart';
import '../../../core/widgets/content_layout.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../../core/widgets/xp_celebration.dart';
import '../../learning/data/learning_repository.dart';
import '../../progress/data/app_state_controller.dart';

class LessonScreen extends ConsumerStatefulWidget {
  const LessonScreen({required this.lessonId, super.key});

  final String lessonId;

  @override
  ConsumerState<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends ConsumerState<LessonScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(appStateProvider.notifier).openLesson(widget.lessonId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(catalogProvider);
    final progress = ref.watch(appStateProvider);
    return catalog.when(
      loading: () => const ContentLayout(child: LoadingStateWidget()),
      error: (error, stack) => const ContentLayout(
        child: ErrorStateWidget(message: 'La leçon ne peut pas être chargée.'),
      ),
      data: (data) {
        final lesson = data.lessonById(widget.lessonId);
        if (lesson == null) {
          return const ContentLayout(
            title: 'Leçon introuvable',
            child: EmptyStateWidget(
              title: 'Contenu introuvable',
              message:
                  'Cette leçon n’est pas présente dans les données locales.',
            ),
          );
        }
        final lessons = data.lessons;
        final index = lessons.indexWhere((item) => item.id == lesson.id);
        final previous = index > 0 ? lessons[index - 1] : null;
        final next = index < lessons.length - 1 ? lessons[index + 1] : null;
        final favorite = progress.favoriteIds.contains(lesson.id);
        final completed = progress.completedLessonIds.contains(lesson.id);

        return ContentLayout(
          title: lesson.title,
          actions: [
            IconButton(
              tooltip: favorite ? 'Retirer des favoris' : 'Ajouter aux favoris',
              onPressed: () =>
                  ref.read(appStateProvider.notifier).toggleFavorite(lesson.id),
              icon: Icon(
                favorite ? Icons.bookmark_rounded : Icons.bookmark_outline,
              ),
            ),
          ],
          child: SelectionArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Chip(
                      avatar: const Icon(Icons.schedule, size: 18),
                      label: Text('${lesson.estimatedMinutes} min'),
                    ),
                    Chip(
                      avatar: const Icon(Icons.signal_cellular_alt, size: 18),
                      label: Text(lesson.difficulty),
                    ),
                    if (completed)
                      const Chip(
                        avatar: Icon(Icons.check_circle, size: 18),
                        label: Text('Terminée'),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  lesson.description,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 22),
                _SectionCard(
                  icon: Icons.flag_outlined,
                  title: 'Objectif pédagogique',
                  child: Text(lesson.objective),
                ),
                const SizedBox(height: 16),
                Text(
                  'Comprendre',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                Text(
                  lesson.content,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(height: 1.65),
                ),
                for (final example in lesson.codeExamples) ...[
                  const SizedBox(height: 22),
                  CodeBlockWidget(
                    code: example.code,
                    language: example.language,
                    title: example.title,
                  ),
                ],
                const SizedBox(height: 22),
                _SectionCard(
                  icon: Icons.lightbulb_outline,
                  title: 'À retenir',
                  child: _BulletList(items: lesson.keyPoints),
                ),
                const SizedBox(height: 16),
                _SectionCard(
                  icon: Icons.warning_amber_rounded,
                  title: 'Erreurs fréquentes',
                  child: _BulletList(items: lesson.commonMistakes),
                ),
                const SizedBox(height: 22),
                FilledButton.icon(
                  onPressed: completed
                      ? null
                      : () {
                          ref
                              .read(appStateProvider.notifier)
                              .completeLesson(
                                lesson.id,
                                lesson.estimatedMinutes,
                                title: lesson.title,
                              );
                          showXpCelebration(
                            context,
                            xp: 20,
                            label: 'Leçon terminée',
                            animated: progress.animationsEnabled,
                            sound: progress.soundsEnabled,
                          );
                        },
                  icon: Icon(completed ? Icons.check : Icons.done_all),
                  label: Text(
                    completed ? 'Leçon terminée' : 'Marquer comme terminée',
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: previous == null
                            ? null
                            : () => context.pushReplacement(
                                '/lessons/${previous.id}',
                              ),
                        icon: const Icon(Icons.arrow_back),
                        label: const Text('Précédente'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.tonalIcon(
                        onPressed: next == null
                            ? null
                            : () => context.pushReplacement(
                                '/lessons/${next.id}',
                              ),
                        icon: const Icon(Icons.arrow_forward),
                        iconAlignment: IconAlignment.end,
                        label: const Text('Suivante'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _BulletList extends StatelessWidget {
  const _BulletList({required this.items});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: items
          .map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('•  '),
                  Expanded(child: Text(item)),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}
