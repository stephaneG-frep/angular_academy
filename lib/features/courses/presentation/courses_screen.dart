import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/content_layout.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../learning/data/learning_repository.dart';
import '../../progress/data/app_state_controller.dart';

class CoursesScreen extends ConsumerStatefulWidget {
  const CoursesScreen({super.key});

  @override
  ConsumerState<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends ConsumerState<CoursesScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(catalogProvider);
    final completed = ref.watch(
      appStateProvider.select((state) => state.completedLessonIds),
    );
    return ContentLayout(
      child: catalog.when(
        loading: () => const LoadingStateWidget(),
        error: (error, stack) =>
            const ErrorStateWidget(message: 'Parcours indisponible.'),
        data: (data) {
          final modules = data.modules.where((module) {
            final query = _query.toLowerCase().trim();
            return query.isEmpty ||
                module.title.toLowerCase().contains(query) ||
                module.lessons.any(
                  (lesson) => lesson.title.toLowerCase().contains(query),
                );
          }).toList();
          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 26, 20, 18),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Votre parcours Angular',
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Des fondations du Web jusqu’au déploiement professionnel.',
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        onChanged: (value) => setState(() => _query = value),
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.search),
                          hintText: 'Rechercher un module ou une leçon',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 410,
                    mainAxisExtent: 252,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final module = modules[index];
                    final done = module.lessons
                        .where((lesson) => completed.contains(lesson.id))
                        .length;
                    final ratio = done / module.lessons.length;
                    return Card(
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => context.push('/courses/${module.id}'),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 50,
                                    height: 50,
                                    decoration: BoxDecoration(
                                      color: Color(
                                        module.color,
                                      ).withValues(alpha: .12),
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    child: Icon(
                                      _iconFor(module.icon),
                                      color: Color(module.color),
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    '${module.order}/8',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.labelLarge,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                module.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 6),
                              Expanded(
                                child: Text(
                                  module.description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Row(
                                children: [
                                  Expanded(
                                    child: LinearProgressIndicator(
                                      value: ratio,
                                      minHeight: 7,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Text('$done/${module.lessons.length}'),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }, childCount: modules.length),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

IconData _iconFor(String name) => switch (name) {
  'language' => Icons.language,
  'code' => Icons.code,
  'angular' => Icons.change_history_rounded,
  'widgets' => Icons.widgets_outlined,
  'hub' => Icons.hub_outlined,
  'route' => Icons.route_outlined,
  'cloud' => Icons.cloud_outlined,
  _ => Icons.rocket_launch_outlined,
};
