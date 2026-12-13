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
  String? edition;
  @override
  Widget build(BuildContext c) {
    final lib = LibraryScope.of(c), editions = lib.translations;
    final selected =
        edition ??
        (widget.original
            ? 'edition.masoretic'
            : lib.pref('translation', 'edition.jps'));
    final rows = lib.readerPassages(selected);
    return PageBody(
      narrow: true,
      children: [
        const BackLink(),
        const PageHeading('Scripture reader', overline: 'SCRIPTURE LIBRARY'),
        DropdownButtonFormField<String>(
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
        if (rows.isEmpty)
          const EmptyState(
            'No passages imported',
            'This edition is registered for future import. Its text and redistribution terms must be verified before inclusion.',
          ),
        for (final row in rows) ...[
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
