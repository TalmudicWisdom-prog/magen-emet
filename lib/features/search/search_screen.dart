import 'package:material_ui/material_ui.dart';

import '../../app/scope.dart';
import '../../core/data/search_index.dart';
import '../../core/design/components.dart';
import '../library/module_screen.dart';
import '../research/entry_screen.dart';
import '../documents/document_reader.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String query = '';
  final ctrl = TextEditingController();
  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) {
    final lib = LibraryScope.of(c),
        q = normalize(query),
        entries = lib.search(query);
    final modules = q.isEmpty
        ? []
        : lib.modules.where((m) => normalize(m.title).contains(q)).toList();
    final categories = [
      if (q.isNotEmpty)
        for (final m in lib.modules)
          for (final cat in m.categories)
            if (normalize(cat.title).contains(q)) (m, cat),
    ];
    final entities = lib.searchEntities(q);
    final pdfMatches = documentMatches(c, query);
    return PageBody(
      narrow: true,
      storageKey: 'search',
      children: [
        const PageHeading(
          'Search the library',
          description:
              'Find entries, passages, original words, and historical sources.',
          overline: 'GLOBAL SEARCH',
        ),
        TextField(
          controller: ctrl,
          decoration: InputDecoration(
            labelText: 'Search research',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: query.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    onPressed: () {
                      ctrl.clear();
                      setState(() => query = '');
                    },
                    icon: const Icon(Icons.close),
                  ),
          ),
          onChanged: (v) => setState(() => query = v),
        ),
        if (q.isEmpty) ...[
          if (lib.documents.isNotEmpty) ...[
            const SectionTitle('PDF resources'),
            for (final doc in lib.documents) EntryTile(lib.entry(doc.entryId)),
          ],
          const SectionTitle('Start with a demonstration'),
          ...entries.where((e) => e.kind == 'Demonstration').map(EntryTile.new),
        ] else ...[
          if (entries.isNotEmpty)
            SectionTitle('Research entries (${entries.length})'),
          ...entries.map(EntryTile.new),
          ...pdfMatches,
          if (entities.isNotEmpty) ...[
            const SectionTitle('References'),
            for (final x in entities)
              ListTile(
                title: Text(x['title']),
                subtitle: Text(x['kind']),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => openPage(c, EntityScreen(x['id'])),
              ),
          ],
          if (modules.isNotEmpty || categories.isNotEmpty) ...[
            const SectionTitle('Module directory'),
            for (final m in modules)
              ListTile(
                title: Text(m.title),
                onTap: () => openPage(c, ModuleScreen(m)),
              ),
            for (final pair in categories)
              ListTile(
                title: Text(pair.$2.title),
                subtitle: Text(pair.$1.title),
                onTap: () => openPage(
                  c,
                  ModuleScreen(pair.$1, initialCategory: pair.$2.id),
                ),
              ),
          ],
          if (entries.isEmpty &&
              pdfMatches.isEmpty &&
              modules.isEmpty &&
              categories.isEmpty &&
              entities.isEmpty)
            const EmptyState(
              'No results',
              'Try a shorter phrase, a passage such as Isa 7:14, or a name.',
            ),
        ],
      ],
    );
  }
}
