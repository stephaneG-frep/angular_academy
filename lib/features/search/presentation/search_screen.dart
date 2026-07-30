import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/content_layout.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../learning/data/learning_repository.dart';
import '../../progress/data/app_state_controller.dart';

enum _SearchType { all, course, lesson, exercise, project, glossary }

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  String _query = '';
  _SearchType _filter = _SearchType.all;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(catalogProvider);
    final history = ref.watch(
      appStateProvider.select((state) => state.searchHistory),
    );
    return ContentLayout(
      title: 'Recherche globale',
      child: catalog.when(
        loading: () => const LoadingStateWidget(),
        error: (error, stack) =>
            const ErrorStateWidget(message: 'Recherche indisponible.'),
        data: (data) {
          final results = _search(data);
          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
                sliver: SliverToBoxAdapter(
                  child: SearchBar(
                    controller: _controller,
                    autoFocus: true,
                    hintText: 'Cours, leçon, exercice, projet, notion…',
                    leading: const Icon(Icons.search),
                    trailing: [
                      if (_query.isNotEmpty)
                        IconButton(
                          tooltip: 'Effacer',
                          onPressed: () {
                            _controller.clear();
                            setState(() => _query = '');
                          },
                          icon: const Icon(Icons.close),
                        ),
                    ],
                    onChanged: (value) => setState(() => _query = value),
                    onSubmitted: (value) =>
                        ref.read(appStateProvider.notifier).addSearch(value),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _SearchType.values.map((type) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(_labelFor(type)),
                          selected: _filter == type,
                          onSelected: (_) => setState(() => _filter = type),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              if (_query.trim().isEmpty && history.isNotEmpty) ...[
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                  sliver: SliverToBoxAdapter(
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Recherches récentes',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        TextButton(
                          onPressed: () => ref
                              .read(appStateProvider.notifier)
                              .clearSearchHistory(),
                          child: const Text('Effacer'),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverList.builder(
                    itemCount: history.length,
                    itemBuilder: (context, index) {
                      final item = history[index];
                      return ListTile(
                        leading: const Icon(Icons.history),
                        title: Text(item),
                        onTap: () {
                          _controller.text = item;
                          setState(() => _query = item);
                        },
                        trailing: IconButton(
                          tooltip: 'Supprimer',
                          onPressed: () => ref
                              .read(appStateProvider.notifier)
                              .removeSearch(item),
                          icon: const Icon(Icons.close),
                        ),
                      );
                    },
                  ),
                ),
              ] else if (_query.trim().length < 2)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyStateWidget(
                    icon: Icons.manage_search,
                    title: 'Que voulez-vous apprendre ?',
                    message:
                        'Saisissez au moins deux caractères pour parcourir tout le contenu.',
                  ),
                )
              else if (results.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyStateWidget(
                    icon: Icons.search_off,
                    title: 'Aucun résultat',
                    message: 'Essayez un autre terme ou modifiez le filtre.',
                  ),
                )
              else ...[
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
                  sliver: SliverToBoxAdapter(
                    child: Text(
                      '${results.length} résultat(s)',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
                  sliver: SliverList.separated(
                    itemCount: results.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 9),
                    itemBuilder: (context, index) {
                      final result = results[index];
                      return Card(
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(14),
                          leading: CircleAvatar(child: Icon(result.icon)),
                          title: _HighlightedText(
                            text: result.title,
                            query: _query.trim(),
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 5),
                            child: _HighlightedText(
                              text: result.description,
                              query: _query.trim(),
                              maxLines: 2,
                            ),
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            ref
                                .read(appStateProvider.notifier)
                                .addSearch(_query);
                            context.push(result.location);
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  List<_SearchResult> _search(LearningCatalog data) {
    final query = _query.trim().toLowerCase();
    if (query.length < 2) return [];
    bool matches(String title, String description) =>
        title.toLowerCase().contains(query) ||
        description.toLowerCase().contains(query);
    bool include(_SearchType type) =>
        _filter == _SearchType.all || _filter == type;

    final results = <_SearchResult>[
      if (include(_SearchType.course))
        ...data.modules
            .where((item) => matches(item.title, item.description))
            .map(
              (item) => _SearchResult(
                title: item.title,
                description: item.description,
                location: '/courses/${item.id}',
                icon: Icons.route_outlined,
              ),
            ),
      if (include(_SearchType.lesson))
        ...data.lessons
            .where(
              (item) => matches(
                item.title,
                '${item.description} ${item.content} ${item.keyPoints.join(' ')}',
              ),
            )
            .map(
              (item) => _SearchResult(
                title: item.title,
                description: item.description,
                location: '/lessons/${item.id}',
                icon: Icons.school_outlined,
              ),
            ),
      if (include(_SearchType.exercise))
        ...data.exercises
            .where(
              (item) =>
                  matches(item.title, '${item.prompt} ${item.explanation}'),
            )
            .map(
              (item) => _SearchResult(
                title: item.title,
                description: item.prompt,
                location: '/exercises/${item.id}',
                icon: Icons.code,
              ),
            ),
      if (include(_SearchType.project))
        ...data.projects
            .where((item) => matches(item.title, item.description))
            .map(
              (item) => _SearchResult(
                title: item.title,
                description: item.description,
                location: '/projects/${item.id}',
                icon: Icons.rocket_launch_outlined,
              ),
            ),
      if (include(_SearchType.glossary))
        ...data.glossary
            .where((item) => matches(item.term, item.definition))
            .map(
              (item) => _SearchResult(
                title: item.term,
                description: item.definition,
                location: '/glossary',
                icon: Icons.menu_book_outlined,
              ),
            ),
    ];
    return results.take(80).toList();
  }

  String _labelFor(_SearchType type) => switch (type) {
    _SearchType.all => 'Tout',
    _SearchType.course => 'Modules',
    _SearchType.lesson => 'Leçons',
    _SearchType.exercise => 'Exercices',
    _SearchType.project => 'Projets',
    _SearchType.glossary => 'Glossaire',
  };
}

class _SearchResult {
  const _SearchResult({
    required this.title,
    required this.description,
    required this.location,
    required this.icon,
  });

  final String title;
  final String description;
  final String location;
  final IconData icon;
}

class _HighlightedText extends StatelessWidget {
  const _HighlightedText({
    required this.text,
    required this.query,
    this.style,
    this.maxLines,
  });

  final String text;
  final String query;
  final TextStyle? style;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final lower = text.toLowerCase();
    final needle = query.toLowerCase();
    final spans = <TextSpan>[];
    var cursor = 0;
    while (needle.isNotEmpty) {
      final index = lower.indexOf(needle, cursor);
      if (index < 0) break;
      if (index > cursor) {
        spans.add(TextSpan(text: text.substring(cursor, index)));
      }
      spans.add(
        TextSpan(
          text: text.substring(index, index + needle.length),
          style: TextStyle(
            color: Theme.of(context).colorScheme.onPrimaryContainer,
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
            fontWeight: FontWeight.w800,
          ),
        ),
      );
      cursor = index + needle.length;
    }
    if (cursor < text.length) spans.add(TextSpan(text: text.substring(cursor)));
    return RichText(
      maxLines: maxLines,
      overflow: maxLines == null ? TextOverflow.clip : TextOverflow.ellipsis,
      text: TextSpan(
        style: style ?? DefaultTextStyle.of(context).style,
        children: spans,
      ),
    );
  }
}
