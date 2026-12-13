import 'package:material_ui/material_ui.dart';

import '../../app/scope.dart';
import '../../app/tutorial.dart';
import '../../core/design/components.dart';
import '../../core/design/dialogs.dart';
import '../research/entry_screen.dart';

const personalViews = [
  'Bookmarks',
  'Favorites',
  'Personal notes',
  'Research collections',
  'Recently viewed entries',
  'Reading history',
];

class SavedScreen extends StatefulWidget {
  const SavedScreen({
    super.key,
    this.initial = 'Bookmarks',
    this.nested = false,
    this.guided = false,
  });
  final String initial;
  final bool nested, guided;
  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  late String filter = widget.initial;
  @override
  Widget build(BuildContext c) {
    final lib = LibraryScope.of(c);
    final records = switch (filter) {
      'Bookmarks' => lib.markedEntries(),
      'Favorites' => lib.markedEntries(favorite: true),
      'Personal notes' => lib.annotated,
      'Recently viewed entries' => lib.recent,
      _ => null,
    };
    return PageBody(
      narrow: true,
      storageKey: 'saved',
      children: [
        if (widget.nested) const BackLink(),
        const PageHeading(
          'Personal Research',
          description:
              'Your reading and annotations are stored on this device.',
          overline: 'SAVED',
        ),
        Wrap(
          spacing: 8,
          children: [
            for (final view in personalViews)
              TourTarget(
                active: widget.guided && view == 'Bookmarks',
                ChoiceChip(
                  label: Text(view),
                  selected: view == filter,
                  onSelected: (_) => setState(() => filter = view),
                ),
              ),
          ],
        ),
        SectionTitle(filter),
        if (records != null) ...[
          for (final e in records)
            EntryTile(
              e,
              detail: filter == 'Personal notes' ? lib.note(e.id) : null,
            ),
          if (records.isEmpty)
            const EmptyState(
              'Nothing here yet',
              'Open a research entry to read, bookmark, or annotate it.',
              icon: Icons.bookmark_border,
            ),
        ],
        if (filter == 'Research collections') ...[
          for (final row in lib.collections)
            Surface(
              padding: EdgeInsets.zero,
              child: ListTile(
                title: Text(row['name']),
                subtitle: Text("${row['count']} entries"),
                trailing: const Icon(Icons.chevron_right),
                onTap: () =>
                    openPage(c, CollectionScreen(row['id'], row['name'])),
              ),
            ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () async {
              final name = await editText(
                c,
                'Collection name',
                action: 'Create',
              );
              if (name != null && name.trim().isNotEmpty) {
                lib.createCollection(name);
              }
            },
            icon: const Icon(Icons.create_new_folder_outlined),
            label: const Text('Create collection'),
          ),
        ],
        if (filter == 'Reading history') ...[
          for (final h in lib.history)
            ListTile(
              title: Text(h['title']),
              subtitle: Text(
                DateTime.parse(h['viewed'])
                    .toLocal()
                    .toString()
                    .split('.')
                    .first,
              ),
              onTap: () => openEntry(c, lib.entry(h['entry'])),
            ),
          if (lib.history.isEmpty)
            const EmptyState(
              'No reading history',
              'Entries appear here after you open them.',
            ),
        ],
      ],
    );
  }
}

class CollectionScreen extends StatelessWidget {
  const CollectionScreen(this.id, this.name, {super.key});
  final int id;
  final String name;
  @override
  Widget build(BuildContext c) {
    final list = LibraryScope.of(c).inCollection(id);
    return PageBody(
      narrow: true,
      children: [
        const BackLink(),
        PageHeading(name, overline: 'RESEARCH COLLECTION'),
        ...list.map(EntryTile.new),
        if (list.isEmpty)
          const EmptyState(
            'Empty collection',
            'Use Collections on a research entry to add it here.',
          ),
      ],
    );
  }
}
