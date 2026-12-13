import 'package:material_ui/material_ui.dart';

import '../../app/scope.dart';
import '../../core/data/models.dart';
import '../../core/design/theme.dart';
import '../research/entry_screen.dart';

String verseText(ResearchEntity x) =>
    x.fields['English translation'] ?? x.fields['Original-language text'] ?? '';

class Comparison extends StatelessWidget {
  const Comparison(this.panels, {super.key});
  final List<ResearchEntity> panels;
  @override
  Widget build(BuildContext c) => LayoutBuilder(
    builder: (context, b) {
      final blocks = panels
          .map((x) => PassageBlock(x, key: ValueKey(x.id)))
          .toList();
      if (blocks.length == 2 &&
          b.maxWidth >=
              585 * MediaQuery.textScalerOf(c).scale(1).clamp(1, 1.5)) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: blocks[0]),
            const SizedBox(width: 10),
            Expanded(child: blocks[1]),
          ],
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: blocks,
      );
    },
  );
}

class PassageBlock extends StatefulWidget {
  const PassageBlock(this.passage, {super.key});
  final ResearchEntity passage;
  @override
  State<PassageBlock> createState() => _PassageBlockState();
}

class _PassageBlockState extends State<PassageBlock> {
  String? selected;
  @override
  Widget build(BuildContext c) {
    final lib = LibraryScope.of(c), base = widget.passage;
    final options = [
      base,
      if (base.fields['End verse'] == null)
        ...lib.verses.where(
          (v) =>
              v.title == base.title &&
              v.fields['Edition'] != base.fields['Edition'] &&
              (lib.pref('original', 'Show') == 'Show' ||
                  !v.fields.containsKey('Original-language text')),
        ),
    ];
    final x = options.where((v) => v.id == selected).firstOrNull ?? base;
    final sameChapter = lib.verses
        .where(
          (v) =>
              v.title == x.title &&
              (x.fields['Edition'] ?? '').startsWith(
                v.fields['Edition'] ?? ' ',
              ),
        )
        .firstOrNull;
    final fallback = options
        .where((v) => v.id.startsWith('verse.'))
        .firstOrNull;
    final chapter = sameChapter ?? fallback;
    final text = verseText(x);
    final focus = base.fields['Focus'];
    final index = focus == null
        ? -1
        : text.toLowerCase().indexOf(focus.toLowerCase());
    final scheme = Theme.of(c).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: .045),
        border: Border(
          left: BorderSide(
            width: 3,
            color: base.fields['Panel'] == 'B'
                ? LibraryDesign.gold
                : scheme.primary,
          ),
        ),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            children: [
              Text(
                x.title,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              if (options.length > 1)
                DropdownButton<String>(
                  value: x.id,
                  underline: const SizedBox.shrink(),
                  style: Theme.of(c).textTheme.bodySmall,
                  items: [
                    for (final o in options)
                      DropdownMenuItem(
                        value: o.id,
                        child: Text(o.fields['Edition'] ?? 'Source'),
                      ),
                  ],
                  onChanged: (s) => setState(() => selected = s),
                )
              else
                Text(
                  x.fields['Edition'] ?? 'Source',
                  style: Theme.of(c).textTheme.bodySmall,
                ),
            ],
          ),
          const SizedBox(height: 4),
          Semantics(
            label: text,
            container: true,
            excludeSemantics: true,
            child: SelectionArea(
              child: Text.rich(
                TextSpan(
                  children: [
                    if (index < 0)
                      TextSpan(text: text)
                    else ...[
                      TextSpan(text: text.substring(0, index)),
                      TextSpan(
                        text: text.substring(index, index + focus!.length),
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          backgroundColor: LibraryDesign.gold.withValues(
                            alpha: .32,
                          ),
                        ),
                      ),
                      TextSpan(text: text.substring(index + focus.length)),
                    ],
                  ],
                ),
                style: const TextStyle(height: 1.55),
              ),
            ),
          ),
          if (chapter != null && chapter.id.startsWith('verse.'))
            TextButton(
              onPressed: () => showChapter(c, chapter),
              child: Text(
                'Read ${x.fields['Book']} ${x.fields['Chapter']}${sameChapter == null ? ' · ${chapter.fields['Edition']}' : ''}',
              ),
            ),
        ],
      ),
    );
  }
}

void showChapter(BuildContext c, ResearchEntity x) {
  final verses = LibraryScope.of(c).chapter(x);
  showModalBottomSheet<void>(
    context: c,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (c) => FractionallySizedBox(
      heightFactor: .88,
      child: Column(
        children: [
          ListTile(
            title: Text(
              '${x.fields['Book']} ${x.fields['Chapter']} · ${x.fields['Edition']}',
              style: serif(c, 23),
            ),
            trailing: IconButton(
              tooltip: 'Close chapter',
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.pop(c),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(18),
              itemCount: verses.length,
              itemBuilder: (c, i) {
                final v = verses[i];
                return Container(
                  color: v.id == x.id
                      ? LibraryDesign.gold.withValues(alpha: .15)
                      : null,
                  padding: const EdgeInsets.all(6),
                  child: fieldText('${v.fields['Verse']}  ${verseText(v)}'),
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}
