import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../app/scope.dart';
import '../../core/design/components.dart';
import '../research/entry_screen.dart';

class ReaderScreen extends StatefulWidget {
  const ReaderScreen({super.key, this.original = false});
  final bool original;
  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  String? edition, chapter;
  @override
  Widget build(BuildContext c) {
    final lib = LibraryScope.of(c);
    final original = lib.pref('original', 'Show') == 'Show';
    final editions = lib.translations
        .where(
          (t) => lib
              .readerPassages(t['id'])
              .any(
                (r) =>
                    original ||
                    jsonDecode(r['fields'])['English translation'] != null,
              ),
        )
        .toList();
    final preferred =
        edition ??
        (widget.original
            ? 'edition.grctr'
            : lib.pref('translation', 'edition.eng-web'));
    final selected = editions.any((t) => t['id'] == preferred)
        ? preferred
        : 'edition.eng-web';
    final rows = lib
        .readerPassages(selected)
        .where(
          (r) =>
              original ||
              jsonDecode(r['fields'])['English translation'] != null,
        );
    String group(Map row) {
      final f = jsonDecode(row['fields']);
      return '${f['Book']} ${f['Chapter']}';
    }

    final chapters = rows.map(group).toSet();
    final current = chapters.contains(chapter) ? chapter : chapters.firstOrNull;
    return PageBody(
      narrow: true,
      lazy: true,
      children: [
        const BackLink(),
        const PageHeading('Scripture reader', overline: 'SCRIPTURE LIBRARY'),
        DropdownButtonFormField<String>(
          key: ValueKey(selected),
          initialValue: selected,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Text edition'),
          items: [
            for (final t in editions)
              DropdownMenuItem(
                value: t['id'] as String,
                child: Text(t['title']),
              ),
          ],
          onChanged: (v) => setState(() => edition = v),
        ),
        const SizedBox(height: 16),
        if (current != null)
          DropdownButtonFormField<String>(
            key: ValueKey('chapter-$selected-$current'),
            initialValue: current,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Chapter'),
            items: [
              for (final book in chapters)
                DropdownMenuItem(value: book, child: Text(book)),
            ],
            onChanged: (v) => setState(() => chapter = v),
          ),
        for (final row in rows.where((r) => group(r) == current)) ...[
          SectionTitle(row['title']),
          for (final f in Map<String, String>.from(
            jsonDecode(row['fields']),
          ).entries)
            if (f.key == 'English translation' ||
                (isOriginalField(f.key) &&
                    lib.pref('original', 'Show') == 'Show'))
              fieldText(f.value, original: isOriginalField(f.key)),
        ],
      ],
    );
  }
}
