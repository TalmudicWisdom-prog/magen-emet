import 'package:material_ui/material_ui.dart';

import '../../app/scope.dart';
import '../../app/tutorial.dart';
import '../../core/data/models.dart';
import '../../core/design/components.dart';
import '../../core/design/theme.dart';
import '../debate/debate_screen.dart';
import '../personal/saved_screen.dart';
import '../scripture/reader_screen.dart';
import '../research/entry_screen.dart';
import '../evidence/evidence_card.dart';

class ModuleScreen extends StatefulWidget {
  const ModuleScreen(
    this.module, {
    super.key,
    this.initialCategory,
    this.guided = false,
  });
  final ResearchModule module;
  final bool guided;
  final String? initialCategory;
  @override
  State<ModuleScreen> createState() => _ModuleScreenState();
}

class _ModuleScreenState extends State<ModuleScreen> {
  late String? category = widget.initialCategory;
  bool chronological = false;
  @override
  Widget build(BuildContext c) {
    final lib = LibraryScope.of(c), m = widget.module;
    final initial = m.categories
        .where((v) => v.id == widget.initialCategory)
        .firstOrNull;
    if (m.id == 'm12') return ReaderScreen(original: initial?.id == 'm12.c2');
    if (m.id == 'm13') {
      return DebateScreen(
        nested: true,
        initial: initial?.title ?? 'Quick responses',
      );
    }
    if (m.id == 'm15') {
      return SavedScreen(nested: true, initial: initial?.title ?? 'Bookmarks');
    }
    final populated = lib.populated;
    final categories = m.categories
        .where((v) => populated.contains(v.id))
        .toList();
    final chosen = categories.where((v) => v.id == category).firstOrNull;
    final results = lib.forModule(
      m,
      category: chosen?.id,
      chronology: m.id == 'm08' || chronological,
    );
    final records = results.where((e) => lib.document(e.id) == null);
    final documents = lib.documents.where(
      (doc) =>
          doc.appearsIn(m.id, category) ||
          results.any((e) => e.id == doc.entryId),
    );
    final reset = chosen != null && widget.initialCategory == null;
    void clear() => setState(() => category = null);
    return PopScope(
      canPop: !reset,
      onPopInvokedWithResult: (pop, _) {
        if (!pop && reset) clear();
      },
      child: PageBody(
        narrow: true,
        lazy: true,
        storageKey: '${m.id}-$category',
        children: [
          if (reset)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: clear,
                icon: const Icon(Icons.arrow_back),
                label: const Text('All categories'),
              ),
            )
          else if (!widget.guided)
            const BackLink(),
          Semantics(
            header: true,
            child: Text(chosen?.title ?? m.title, style: serif(c, 28)),
          ),
          const SizedBox(height: 10),
          if (chosen == null)
            Wrap(
              spacing: 7,
              runSpacing: 6,
              children: [
                for (final cat in categories)
                  TourTarget(
                    active: widget.guided && cat.id == 'm01.c2',
                    ActionChip(
                      label: Text(cat.title),
                      materialTapTargetSize: MaterialTapTargetSize.padded,
                      onPressed: () => setState(() => category = cat.id),
                    ),
                  ),
              ],
            ),
          if (m.id == 'm05')
            Wrap(
              spacing: 8,
              children: [
                for (final v in [false, true])
                  ChoiceChip(
                    label: Text(v ? 'Chronological' : 'Alphabetical'),
                    selected: chronological,
                    onSelected: (_) => setState(() => chronological = v),
                  ),
              ],
            ),
          if (m.id == 'm08' && chosen == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Text(
                'The count of 21 follows Roman Catholic usage. Eastern Orthodox churches traditionally recognize the first seven and Oriental Orthodox churches the first three. Regional meetings are shown alongside them.',
              ),
            ),
          const SizedBox(height: 10),
          for (final e in records) EvidenceCard(e, key: ValueKey(e.id)),
          if (documents.isNotEmpty) ...[
            const SectionTitle('Sources & further reading'),
            for (final doc in documents) EntryTile(lib.entry(doc.entryId)),
          ],
        ],
      ),
    );
  }
}
