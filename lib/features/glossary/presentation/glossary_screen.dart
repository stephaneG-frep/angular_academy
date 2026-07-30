import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/content_layout.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../learning/data/learning_repository.dart';
import '../../progress/data/app_state_controller.dart';

class GlossaryScreen extends ConsumerStatefulWidget {
  const GlossaryScreen({super.key});

  @override
  ConsumerState<GlossaryScreen> createState() => _GlossaryScreenState();
}

class _GlossaryScreenState extends ConsumerState<GlossaryScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(catalogProvider);
    final favorites = ref.watch(
      appStateProvider.select((state) => state.favoriteIds),
    );
    return ContentLayout(
      title: 'Glossaire Angular',
      child: catalog.when(
        loading: () => const LoadingStateWidget(),
        error: (error, stack) =>
            const ErrorStateWidget(message: 'Glossaire indisponible.'),
        data: (data) {
          final terms = data.glossary.where((term) {
            final query = _query.toLowerCase().trim();
            return query.isEmpty ||
                term.term.toLowerCase().contains(query) ||
                term.definition.toLowerCase().contains(query);
          }).toList()..sort((a, b) => a.term.compareTo(b.term));
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TextField(
                onChanged: (value) => setState(() => _query = value),
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'Rechercher une notion',
                ),
              ),
              const SizedBox(height: 18),
              ...terms.map(
                (term) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: ExpansionTile(
                      title: Text(
                        term.term,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      trailing: IconButton(
                        tooltip: 'Favori',
                        onPressed: () => ref
                            .read(appStateProvider.notifier)
                            .toggleFavorite(term.id),
                        icon: Icon(
                          favorites.contains(term.id)
                              ? Icons.bookmark
                              : Icons.bookmark_outline,
                        ),
                      ),
                      childrenPadding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                      expandedCrossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(term.definition),
                        const SizedBox(height: 10),
                        SelectableText(
                          term.example,
                          style: const TextStyle(fontFamily: 'monospace'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
