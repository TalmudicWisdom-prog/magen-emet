import 'package:material_ui/material_ui.dart';

import '../../app/scope.dart';
import '../../core/data/models.dart';
import '../../core/design/components.dart';
import '../../core/design/theme.dart';
import '../debate/debate_screen.dart';
import '../personal/saved_screen.dart';
import '../scripture/reader_screen.dart';
import '../research/entry_screen.dart';

class ModuleScreen extends StatefulWidget {
  const ModuleScreen(this.module, {super.key, this.initialCategory});
  final ResearchModule module;
  final String? initialCategory;
  @override
  State<ModuleScreen> createState() => _ModuleScreenState();
}

class _ModuleScreenState extends State<ModuleScreen> {
  late String? category = widget.initialCategory;
  bool chronological = false;
  @override
  Widget build(BuildContext c) {
    final m = widget.module, lib = LibraryScope.of(c);
    final results = lib.forModule(
      m,
      category: category,
      chronology: m.id == 'm08' || chronological,
    );
    final tool = ['m12', 'm13', 'm15'].contains(m.id);
    final documents = lib.documents.where(
      (doc) => doc.appearsIn(m.id, category),
    );
    return PageBody(
      narrow: true,
      storageKey: m.id,
      children: [
        const BackLink(),
        PageHeading(
          m.title,
          description: m.description,
          overline: 'MODULE ${m.number}  /  ${m.group.toUpperCase()}',
        ),
        if (tool) ...[
          const SectionTitle('Browse'),
          for (final cat in m.categories)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Surface(
                padding: EdgeInsets.zero,
                child: ListTile(
                  leading: Icon(moduleIcons[int.parse(m.number) - 1]),
                  title: Text(cat.title),
                  trailing: const Icon(Icons.arrow_forward, size: 18),
                  onTap: () => openPage(c, switch (m.id) {
                    'm12' => ReaderScreen(
                      original: cat.title == 'Original languages',
                    ),
                    'm13' => DebateScreen(nested: true, initial: cat.title),
                    _ => SavedScreen(nested: true, initial: cat.title),
                  }),
                ),
              ),
            ),
        ],
        if (!tool) ...[
          const SectionTitle('Categories'),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('All'),
                selected: category == null,
                onSelected: (_) => setState(() => category = null),
              ),
              for (final cat in m.categories)
                ChoiceChip(
                  label: Text(cat.title),
                  selected: category == cat.id,
                  onSelected: (_) => setState(() => category = cat.id),
                ),
            ],
          ),
          if (documents.isNotEmpty) ...[
            const SectionTitle('PDF resources'),
            for (final doc in documents) EntryTile(lib.entry(doc.entryId)),
          ],
          if (results.isNotEmpty || documents.isEmpty)
            SectionTitle(
              m.id == 'm08'
                  ? 'Council timeline'
                  : m.id == 'm14'
                  ? 'Library resources'
                  : m.id == 'm05' || m.id == 'm06'
                  ? 'Directory and research'
                  : 'Research entries',
            ),
          if (m.id == 'm05')
            Wrap(
              spacing: 8,
              children: [
                for (final v in [false, true])
                  ChoiceChip(
                    label: Text(v ? 'Chronological' : 'Alphabetical'),
                    selected: chronological == v,
                    onSelected: (_) => setState(() => chronological = v),
                  ),
              ],
            ),
          for (final e in results)
            EntryTile(
              e,
              detail: chronological || m.id == 'm08'
                  ? lib.periodFor(e.id)
                  : null,
            ),
          if (results.isEmpty && documents.isEmpty)
            const EmptyState(
              'No entries in this collection',
              'Research records will appear here when an editor imports a content package.',
            ),
        ],
      ],
    );
  }
}
