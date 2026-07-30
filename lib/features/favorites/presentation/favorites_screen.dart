import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/content_layout.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../learning/data/learning_repository.dart';
import '../../progress/data/app_state_controller.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(
      appStateProvider.select((state) => state.favoriteIds),
    );
    final catalog = ref.watch(catalogProvider);
    return ContentLayout(
      title: 'Mes favoris',
      child: catalog.when(
        loading: () => const LoadingStateWidget(),
        error: (error, stack) =>
            const ErrorStateWidget(message: 'Favoris indisponibles.'),
        data: (data) {
          final lessons = data.lessons.where(
            (item) => favorites.contains(item.id),
          );
          final projects = data.projects.where(
            (item) => favorites.contains(item.id),
          );
          final terms = data.glossary.where(
            (item) => favorites.contains(item.id),
          );
          final count = lessons.length + projects.length + terms.length;
          if (count == 0) {
            return const EmptyStateWidget(
              icon: Icons.bookmark_outline,
              title: 'Aucun favori',
              message:
                  'Ajoutez une leçon, un projet ou une notion pour la retrouver ici.',
            );
          }
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (lessons.isNotEmpty) ...[
                const _Heading('Leçons'),
                ...lessons.map(
                  (lesson) => _FavoriteTile(
                    icon: Icons.school_outlined,
                    title: lesson.title,
                    onTap: () => context.push('/lessons/${lesson.id}'),
                    onRemove: () => ref
                        .read(appStateProvider.notifier)
                        .toggleFavorite(lesson.id),
                  ),
                ),
              ],
              if (projects.isNotEmpty) ...[
                const _Heading('Projets'),
                ...projects.map(
                  (project) => _FavoriteTile(
                    icon: Icons.rocket_launch_outlined,
                    title: project.title,
                    onTap: () => context.push('/projects/${project.id}'),
                    onRemove: () => ref
                        .read(appStateProvider.notifier)
                        .toggleFavorite(project.id),
                  ),
                ),
              ],
              if (terms.isNotEmpty) ...[
                const _Heading('Glossaire'),
                ...terms.map(
                  (term) => _FavoriteTile(
                    icon: Icons.menu_book_outlined,
                    title: term.term,
                    onTap: () => context.push('/glossary'),
                    onRemove: () => ref
                        .read(appStateProvider.notifier)
                        .toggleFavorite(term.id),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 14, 4, 10),
    child: Text(
      text,
      style: Theme.of(
        context,
      ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
    ),
  );
}

class _FavoriteTile extends StatelessWidget {
  const _FavoriteTile({
    required this.icon,
    required this.title,
    required this.onTap,
    required this.onRemove,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: ListTile(
          onTap: onTap,
          leading: Icon(icon),
          title: Text(title),
          trailing: IconButton(
            tooltip: 'Retirer des favoris',
            onPressed: onRemove,
            icon: const Icon(Icons.bookmark_remove_outlined),
          ),
        ),
      ),
    );
  }
}
