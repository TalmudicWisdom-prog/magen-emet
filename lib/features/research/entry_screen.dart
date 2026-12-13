import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../app/scope.dart';
import '../../core/data/models.dart';
import '../../core/design/components.dart';
import '../../core/design/dialogs.dart';
import '../../core/design/theme.dart';
import '../evidence/evidence_card.dart';
import '../documents/document_reader.dart';

void openEntry(BuildContext c, Entry entry) {
  LibraryScope.of(c).visit(entry.id);
  openPage(c, EntryScreen(entry.id));
}

class ResearchPreview extends StatelessWidget {
  const ResearchPreview(this.entry, {super.key});
  final Entry entry;
  @override
  Widget build(BuildContext c) {
    final lib = LibraryScope.of(c);
    final refs = lib.refs(entry.id).map(ResearchEntity.new);
    final panels = refs.where((x) => x.fields.containsKey('Panel')).toList()
      ..sort((a, b) => a.fields['Panel']!.compareTo(b.fields['Panel']!));
    final snippet = [
      if (panels.isNotEmpty) panels.map((x) => x.title).join('   /   '),
      if (entry.kind == 'Directory profile' || entry.id.startsWith('council.'))
        ?lib.periodFor(entry.id),
      entry.summary,
    ].join('\n');
    return EntryTile(entry, detail: snippet);
  }
}

class EntryTile extends StatelessWidget {
  const EntryTile(this.entry, {super.key, this.detail});
  final Entry entry;
  final String? detail;
  @override
  Widget build(BuildContext c) {
    final lib = LibraryScope.of(c);
    final doc = lib.document(entry.id);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Surface(
        onTap: () => openEntry(c, entry),
        child: Row(
          children: [
            SymbolTile(
              doc != null
                  ? Icons.picture_as_pdf_outlined
                  : entry.kind == 'Directory profile'
                  ? Icons.person_outline
                  : Icons.article_outlined,
              LibraryDesign.tones[doc == null ? 0 : 1],
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entry.title, style: serif(c, 20)),
                  const SizedBox(height: 4),
                  Text(
                    detail ??
                        (doc != null
                            ? 'PDF · ${doc.count} pages · ${entry.evidence}'
                            : '${entry.kind} · ${lib.categoryName(entry)}'),
                    style: detail == null
                        ? Theme.of(c).textTheme.bodySmall
                        : Theme.of(c).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, size: 19),
          ],
        ),
      ),
    );
  }
}

Future<void> copyText(BuildContext c, String text, String label) async {
  try {
    await Clipboard.setData(ClipboardData(text: text));
    if (c.mounted) inform(c, '$label copied.');
  } on PlatformException {
    if (c.mounted) {
      inform(c, 'Clipboard access is unavailable. Select the text to copy it.');
    }
  }
}

String citationText(List<Json> refs) => refs
    .where(
      (r) => const ['citation', 'passage', 'publication'].contains(r['kind']),
    )
    .map((r) => ResearchEntity(r).citationText)
    .toSet()
    .join('\n');

bool isOriginalField(String name) =>
    ['Original-language text', 'Original word'].contains(name);
Widget fieldText(String text, {bool original = false}) {
  final rtl =
      original &&
      RegExp(
        r'[\u0590-\u05ff\u0700-\u074f\u{10840}-\u{1085f}]',
        unicode: true,
      ).hasMatch(text);
  final direction = rtl ? TextDirection.rtl : TextDirection.ltr;
  return Semantics(
    container: true,
    excludeSemantics: true,
    label: text,
    textDirection: direction,
    child: SelectionArea(
      child: Text(
        text,
        textDirection: direction,
        style: TextStyle(
          height: 1.55,
          fontFamily: rtl ? 'Hebrew' : null,
          fontSize: original ? 22 : null,
        ),
      ),
    ),
  );
}

class EntryScreen extends StatelessWidget {
  const EntryScreen(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext c) {
    final lib = LibraryScope.of(c),
        e = lib.entry(id),
        source = lib.source(e.source),
        refs = lib.refs(id),
        related = lib.related(id);
    final doc = lib.document(id);
    final citations = citationText(refs);
    final note = lib.note(id);
    return PageBody(
      narrow: true,
      children: [
        const BackLink(),
        if (doc == null)
          EvidenceCard(e, detail: true)
        else ...[
          PageHeading(
            e.title,
            description: e.summary,
            overline: 'PDF  /  ${e.evidence.toUpperCase()}',
          ),
          DocumentActions(doc),
        ],
        Wrap(
          spacing: 4,
          children: [
            TextButton.icon(
              onPressed: () => lib.toggle(id),
              icon: Icon(
                lib.marked(id) ? Icons.bookmark : Icons.bookmark_border,
              ),
              label: Text(lib.marked(id) ? 'Bookmarked' : 'Bookmark'),
            ),
            TextButton.icon(
              onPressed: () => lib.toggle(id, favorite: true),
              icon: Icon(
                lib.marked(id, favorite: true) ? Icons.star : Icons.star_border,
              ),
              label: const Text('Favorite'),
            ),
            TextButton.icon(
              onPressed: () => openPage(c, EntryCollections(id)),
              icon: const Icon(Icons.create_new_folder_outlined),
              label: const Text('Collections'),
            ),
            TextButton.icon(
              onPressed: () async {
                final value = await editText(
                  c,
                  'Personal note',
                  initial: note,
                  lines: 4,
                );
                if (value != null) lib.setNote(id, value);
              },
              icon: const Icon(Icons.edit_note),
              label: Text(note.isEmpty ? 'Add note' : 'Edit note'),
            ),
          ],
        ),
        if (note.isNotEmpty)
          Surface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Personal note', style: label(c)),
                fieldText(note),
              ],
            ),
          ),
        if (refs.isNotEmpty) const SectionTitle('Sources & further reading'),
        for (final d in lib.documents)
          if (d.links[id] case final page?) DocumentLink(d, page),
        if (e.fields['Primary source'] case final primary?) fieldText(primary),
        if (e.fields['Academic references'] case final sources?)
          fieldText(sources),
        for (final r in refs)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Surface(
              padding: EdgeInsets.zero,
              child: ListTile(
                title: Text(r['title']),
                subtitle: Text('${r['kind']} · ${r['role']}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => openPage(c, EntityScreen(r['id'])),
              ),
            ),
          ),
        if (citations.isNotEmpty)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => copyText(c, citations, 'References'),
              icon: const Icon(Icons.content_copy, size: 17),
              label: const Text('Copy citations and references'),
            ),
          ),
        if (related.isNotEmpty) ...[
          const SectionTitle('Related research'),
          ...related.map(EntryTile.new),
        ],
        const SectionTitle('Record details'),
        Surface(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(lib.categoryName(e)),
              Text('${e.status} · ${e.evidence}'),
              SelectableText(e.id),
              Text('Last updated ${e.updated}'),
              const Divider(),
              Text(source['title']),
              Text(source['attribution']),
              Text('${source['license']} · ${source['status']}'),
              if (lib.tags(id).isNotEmpty)
                Text(lib.tags(id).map((r) => '#${r['tag']}').join('   ')),
            ],
          ),
        ),
      ],
    );
  }
}

class EntityScreen extends StatelessWidget {
  const EntityScreen(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext c) {
    final lib = LibraryScope.of(c),
        x = lib.entity(id),
        fields = x.fields,
        source = lib.source(x.source);
    final links = lib.linksFrom(id);
    final entries = lib.referringEntries(id);
    return PageBody(
      narrow: true,
      children: [
        const BackLink(),
        PageHeading(x.title, overline: x.kind.toUpperCase()),
        for (final f in fields.entries)
          if (f.key != 'Sort year' &&
              (lib.pref('original', 'Show') == 'Show' ||
                  !isOriginalField(f.key))) ...[
            SectionTitle(f.key),
            fieldText(f.value, original: isOriginalField(f.key)),
          ],
        for (final l in links)
          ListTile(
            title: Text(l['title']),
            subtitle: Text(l['role']),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => openPage(c, EntityScreen(l['id'])),
          ),
        if (entries.isNotEmpty) ...[
          const SectionTitle('Referenced by'),
          ...entries.map(EntryTile.new),
        ],
        const SectionTitle('Source attribution'),
        Text(source['title']),
        Text('${source['license']} · ${source['status']}'),
      ],
    );
  }
}

class EntryCollections extends StatelessWidget {
  const EntryCollections(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext c) {
    final lib = LibraryScope.of(c);
    return PageBody(
      narrow: true,
      children: [
        const BackLink(),
        PageHeading('Add to collections', description: lib.entry(id).title),
        for (final row in lib.collections)
          CheckboxListTile(
            value: lib.inCollection(row['id']).any((e) => e.id == id),
            title: Text(row['name']),
            onChanged: (v) => lib.collect(row['id'], id, v!),
          ),
        OutlinedButton.icon(
          onPressed: () async {
            final name = await editText(c, 'Collection name', action: 'Create');
            if (name != null && name.trim().isNotEmpty) {
              lib.collect(lib.createCollection(name), id, true);
            }
          },
          icon: const Icon(Icons.add),
          label: const Text('Create collection'),
        ),
      ],
    );
  }
}
