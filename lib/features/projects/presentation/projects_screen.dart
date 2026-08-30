import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/content_layout.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../learning/data/learning_repository.dart';
import '../../progress/data/app_state_controller.dart';

class ProjectsScreen extends ConsumerWidget {
  const ProjectsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(catalogProvider);
    final completed = ref.watch(
      appStateProvider.select((state) => state.completedProjectIds),
    );
    return ContentLayout(
      child: catalog.when(
        loading: () => const LoadingStateWidget(),
        error: (error, stack) =>
            const ErrorStateWidget(message: 'Projets indisponibles.'),
        data: (data) => CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 26, 20, 18),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Construire pour apprendre',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${data.projects.length} projets progressifs, des premiers composants aux applications complètes.',
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 420,
                  mainAxisExtent: 250,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                delegate: SliverChildBuilderDelegate((context, index) {
                  final project = data.projects[index];
                  final done = completed.contains(project.id);
                  return Card(
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => context.push('/projects/${project.id}'),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  child: done
                                      ? const Icon(Icons.check)
                                      : Text('${index + 1}'),
                                ),
                                const Spacer(),
                                Chip(label: Text(project.difficulty)),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Text(
                              project.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 7),
                            Expanded(
                              child: Text(
                                project.description,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Row(
                              children: [
                                const Icon(Icons.schedule, size: 18),
                                const SizedBox(width: 6),
                                Text('${project.minutes} min'),
                                const Spacer(),
                                const Icon(Icons.bolt, size: 18),
                                Text('${project.xp} XP'),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }, childCount: data.projects.length),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
