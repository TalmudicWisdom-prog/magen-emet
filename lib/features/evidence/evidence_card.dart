import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/scope.dart';
import '../../app/tutorial.dart';
import '../../core/data/models.dart';
import '../../core/design/components.dart';
import '../../core/design/theme.dart';
import '../documents/document_reader.dart';
import '../research/entry_screen.dart';
import 'passages.dart';

String responseFor(Entry e) => e.fields['Quick response'] ?? e.summary;

class EvidenceCard extends StatelessWidget {
  const EvidenceCard(
    this.entry, {
    super.key,
    this.detail = false,
    this.debate = false,
    this.academic = false,
    this.guided = false,
  });
  final Entry entry;
  final bool detail, debate, academic, guided;
  @override
  Widget build(BuildContext c) {
    final lib = LibraryScope.of(c), e = entry, f = e.fields;
    final refs = lib.refs(e.id);
    final entities = refs.map(ResearchEntity.new).toList();
    final panels =
        entities
            .where((x) => x.kind == 'passage' && x.fields.containsKey('Panel'))
            .toList()
          ..sort((a, b) => a.fields['Panel']!.compareTo(b.fields['Panel']!));
    final sources = <String>{
      for (final r in entities)
        if (['passage', 'citation', 'publication'].contains(r.kind))
          r.citationText,
      ?f['Primary source'],
      ?f['Academic references'],
    };
    final citations = sources.join('\n');
    final issue = f['Issue'] ?? lib.categoryName(e);
    final period = entities
        .map((r) => r.fields['Date'] ?? r.fields['Directory period'])
        .nonNulls
        .firstOrNull;
    final answer = responseFor(e);
    final analysisKeys = [
      'Academic response',
      'Historical context',
      'Reading context',
      'Original claim',
      'Participants',
      'Textual question',
      'Jewish interpretation',
      'Christian interpretation',
      'Consequences',
      'Effects on Jewish communities',
      'Critical analysis',
      'Counterarguments',
      'Critical response',
      'Scholarly disagreements',
    ];
    final copiedResponse = academic
        ? [
            answer,
            for (final key in analysisKeys)
              if (f[key] case final value?) '$key\n$value',
            if (citations.isNotEmpty) citations,
          ].join('\n\n')
        : answer;
    final original = lib.pref('original', 'Show') == 'Show';
    final focused = debate ? answer : e.summary;
    final accent = Theme.of(c).colorScheme.primary;
    final actions = TourTarget(
      active: guided,
      Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          TextButton.icon(
            onPressed: () => copyText(c, copiedResponse, 'Response'),
            icon: const Icon(Icons.copy, size: 17),
            label: const Text('Copy response'),
          ),
          if (citations.isNotEmpty)
            TextButton.icon(
              onPressed: () => copyText(c, citations, 'References'),
              icon: const Icon(Icons.format_quote),
              label: const Text('Copy references'),
            ),
          if (!detail)
            IconButton(
              tooltip: lib.marked(e.id) ? 'Remove bookmark' : 'Bookmark',
              onPressed: () => lib.toggle(e.id),
              icon: Icon(
                lib.marked(e.id) ? Icons.bookmark : Icons.bookmark_border,
              ),
            ),
          Builder(
            builder: (button) => IconButton(
              tooltip: 'Share evidence',
              icon: const Icon(Icons.share_outlined),
              onPressed: () async {
                final box = button.findRenderObject() as RenderBox;
                final message = [
                  e.title,
                  answer,
                  if (citations.isNotEmpty) citations,
                ].join('\n\n');
                try {
                  final result = await SharePlus.instance.share(
                    ShareParams(
                      text: message,
                      sharePositionOrigin:
                          box.localToGlobal(Offset.zero) & box.size,
                    ),
                  );
                  if (result.status == ShareResultStatus.unavailable &&
                      c.mounted) {
                    await copyText(c, message, 'Evidence');
                  }
                } catch (_) {
                  if (c.mounted) await copyText(c, message, 'Evidence');
                }
              },
            ),
          ),
          if (!detail)
            TextButton.icon(
              onPressed: () => openEntry(c, e),
              icon: const Icon(Icons.notes_outlined),
              label: const Text('Study & notes'),
            ),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Surface(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              [?period, issue, e.evidence].join('  ·  '),
              style: Theme.of(c).textTheme.bodySmall
                  ?.copyWith(color: accent, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Semantics(
              header: true,
              child: Text(e.title, style: serif(c, detail ? 29 : 24)),
            ),
            const SizedBox(height: 10),
            if (debate) ...[fieldText(focused), actions],
            if (entities.any((x) => x.kind == 'lineage')) ...[
              if (f['Textual evidence'] case final text?) fieldText(text),
              Wrap(
                spacing: 8,
                children: [
                  for (final v in lib.verses.where(
                    (v) =>
                        v.fields['Edition'] == 'WEB' &&
                        ['Matthew 1:1', 'Luke 3:23'].contains(v.title),
                  ))
                    TextButton(
                      onPressed: () => showChapter(c, v),
                      child: Text(
                        'Read ${v.fields['Book']} ${v.fields['Chapter']}',
                      ),
                    ),
                ],
              ),
            ],
            if (panels.isNotEmpty) Comparison(panels),
            for (final x in entities.where(
              (x) => x.kind == 'word' && x.fields['Transliteration'] != null,
            ))
              if (original) WordPanel(x),
            for (final x in entities.where((x) => x.kind == 'lineage'))
              Lineage(x),
            if (original)
              if (f['Original-language text'] case final String s)
                fieldText(s, original: true),
            for (final k in [
              if (!entities.any((x) => x.kind == 'lineage')) 'Textual evidence',
              'English translation',
              'Decisions and decrees',
              'Source argument',
            ])
              if (f[k] case final v?) _Part(k, v),
            if (!debate && (answer == focused || !answer.startsWith(focused)))
              fieldText(focused),
            if (f['Fulfillment assessment'] case final assessment?)
              Container(
                margin: const EdgeInsets.only(top: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: LibraryDesign.gold.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: _Part('Fulfillment assessment', assessment),
              ),
            if (!debate &&
                answer != focused &&
                !f.containsKey('Decisions and decrees'))
              _Part('Quick response', answer),
            if (debate &&
                answer != e.summary &&
                !answer.contains(e.summary) &&
                academic)
              _Part('Reading context', e.summary),
            if (!debate) actions,
            if (analysisKeys.any(f.containsKey) ||
                entities.any(
                  (v) =>
                      v.kind == 'passage' &&
                      v.fields.containsKey('Original-language text'),
                ))
              ExpansionTile(
                key: PageStorageKey('analysis-${e.id}-$academic'),
                tilePadding: EdgeInsets.zero,
                initiallyExpanded: academic,
                expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
                title: Text(
                  'Analysis & alternative readings',
                  style: TextStyle(color: accent, fontWeight: FontWeight.w600),
                ),
                children: [
                  if (original)
                    for (final x in entities.where(
                      (v) =>
                          v.kind == 'passage' &&
                          v.fields.containsKey('Original-language text') &&
                          !v.fields.containsKey('Panel'),
                    ))
                      _Part(
                        '${x.title} · ${x.fields['Edition']}',
                        x.fields['Original-language text']!,
                        original: true,
                      ),
                  for (final k in analysisKeys)
                    if (f[k] case final s?) _Part(k, s),
                ],
              ),
            if (!detail)
              ExpansionTile(
                key: PageStorageKey('sources-${e.id}-$academic'),
                tilePadding: EdgeInsets.zero,
                initiallyExpanded: academic,
                title: const Text('Sources & related research'),
                expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (citations.isNotEmpty) fieldText(citations),
                  for (final d in lib.documents)
                    if (d.links[e.id] case final page?) DocumentLink(d, page),
                  ...lib
                      .related(e.id)
                      .where((e) => lib.document(e.id) == null)
                      .map(EntryTile.new),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _Part extends StatelessWidget {
  const _Part(this.title, this.body, {this.original = false});
  final String title, body;
  final bool original;
  @override
  Widget build(BuildContext c) => Padding(
    padding: const EdgeInsets.only(top: 8, bottom: 6),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        fieldText(body, original: original),
      ],
    ),
  );
}

class WordPanel extends StatelessWidget {
  const WordPanel(this.x, {super.key});
  final ResearchEntity x;
  @override
  Widget build(BuildContext c) {
    final f = x.fields;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Wrap(
        spacing: 16,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          fieldText(f['Original word'] ?? x.title, original: true),
          Text(f['Transliteration']!, style: serif(c, 18)),
          if (f['Grammar'] case final s?)
            Text(s, style: Theme.of(c).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class Lineage extends StatelessWidget {
  const Lineage(this.line, {super.key});
  final ResearchEntity line;
  @override
  Widget build(BuildContext c) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(line.title, style: const TextStyle(fontWeight: FontWeight.w700)),
        for (final side in ['Matthew', 'Luke'])
          if (line.fields[side] case final s?)
            Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '$side   ',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    TextSpan(text: s),
                  ],
                ),
                style: const TextStyle(height: 1.55),
              ),
            ),
      ],
    ),
  );
}
