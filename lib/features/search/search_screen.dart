import 'package:material_ui/material_ui.dart';

import '../../app/scope.dart';
import '../../app/tutorial.dart';
import '../../core/design/theme.dart';
import '../../core/data/models.dart';
import '../../core/data/search_index.dart';
import '../../core/design/components.dart';
import '../library/module_screen.dart';
import '../research/entry_screen.dart';
import '../documents/document_reader.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.guided = false});
  final bool guided;
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  static const filters = [
    'All',
    'Sources',
    'Contradictions',
    'Prophecies',
    'Languages',
    'History',
    'Scripture',
  ];
  String filter = 'All';
  late String query = widget.guided ? 'Matthew 1:16' : '';
  late final ctrl = TextEditingController(text: query);
  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) {
    final lib = LibraryScope.of(c),
        q = normalize(query),
        all = filter == 'All',
        pdf = filter == 'Sources',
        scripture = filter == 'Scripture';
    final browse = q.isEmpty && all;
    final allowed = switch (filter) {
      'Contradictions' => ['m01'],
      'Prophecies' => ['m03'],
      'Languages' => ['m04'],
      'History' => ['m05', 'm06', 'm07', 'm08', 'm09', 'm10', 'm11'],
      _ => <String>[],
    };
    final ids = {
      for (final m in lib.modules)
        if (allowed.contains(m.id)) ...lib.forModule(m).map((e) => e.id),
    };
    final matches = browse
        ? [
            for (final id in [
              'nt.001',
              'study.isaiah',
              'profile.tacitus',
              'council.nicaea-i',
            ])
              lib.entry(id),
          ]
        : lib.search(query);
    final entries = matches
        .where(
          (e) =>
              lib.document(e.id) == null &&
              (all ||
                  ids.contains(e.id) ||
                  (filter == 'Prophecies' && e.id.startsWith('prophecy.'))),
        )
        .toList();
    final documents = matches
        .where((e) => lib.document(e.id) != null && (all || pdf))
        .toList();
    final modules = !all || q.isEmpty
        ? []
        : lib.modules.where((m) => normalize(m.title).contains(q)).toList();
    final categories = [
      if (q.isNotEmpty && all)
        for (final m in lib.modules)
          for (final cat in m.categories)
            if (normalize(cat.title).contains(q) &&
                (lib.populated.contains(cat.id) ||
                    ['m12', 'm13', 'm15'].contains(m.id)))
              (m, cat),
    ];
    final entities = all || scripture
        ? (scripture && q.isEmpty
                  ? lib.db.select(
                      "SELECT * FROM entities WHERE id LIKE 'verse.%' ORDER BY title",
                    )
                  : lib.searchEntities(q))
              .where(
                (r) => scripture
                    ? r['kind'] == 'passage'
                    : !r['id'].toString().endsWith('.a') &&
                          !r['id'].toString().endsWith('.b'),
              )
              .toList()
        : <Json>[];
    final pdfMatches = all || pdf ? documentMatches(c, query) : <Widget>[];
    return PageBody(
      narrow: true,
      storageKey: 'search',
      lazy: true,
      children: [
        if (!widget.guided)
          Padding(
            padding: const EdgeInsets.only(bottom: 15),
            child: Text('Search the library', style: serif(c, 28)),
          ),
        TourTarget(
          active: widget.guided,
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
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final option in filters)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(option),
                    selected: option == filter,
                    onSelected: (_) => setState(() => filter = option),
                  ),
                ),
            ],
          ),
        ),
        if (browse) const SectionTitle('Explore research'),
        if (entries.isNotEmpty && !browse)
          SectionTitle('Research entries (${entries.length})'),
        for (final e in entries) ResearchPreview(e),
        if (documents.isNotEmpty) ...[
          const SectionTitle('PDF resources'),
          for (final e in documents) EntryTile(e),
        ],
        if (all || pdf) ...pdfMatches,
        if (!browse) ...[
          if (entities.isNotEmpty) ...[
            const SectionTitle('References'),
            for (final x in entities) _Reference(ResearchEntity(x)),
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
              documents.isEmpty &&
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

class _Reference extends StatelessWidget {
  const _Reference(this.x);
  final ResearchEntity x;
  @override
  Widget build(BuildContext c) {
    final f = x.fields;
    return ListTile(
      title: Text(x.citationText),
      subtitle: Text(
        f['English translation'] ??
            (LibraryScope.of(c).pref('original', 'Show') == 'Show'
                ? f['Original-language text']
                : null) ??
            x.kind,
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => openPage(c, EntityScreen(x.id)),
    );
  }
}
