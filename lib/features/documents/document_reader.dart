import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/scope.dart';
import '../../core/data/documents.dart';
import '../../core/data/search_index.dart';
import '../../core/design/components.dart';
import '../../core/design/dialogs.dart';
import '../../core/design/theme.dart';
import '../../core/platform/original_pdf.dart'
    if (dart.library.js_interop) '../../core/platform/original_pdf_web.dart';

Future<void> _original(
  BuildContext c,
  LibraryDocument doc,
  int page, {
  bool download = false,
}) async {
  try {
    await openOriginal(doc, page, download: download);
  } catch (_) {
    if (c.mounted) {
      inform(c, 'Could not open the original file. Try reading it in the app.');
    }
  }
}

void readDocument(BuildContext c, LibraryDocument document, int page) {
  final lib = LibraryScope.of(c);
  if (lib.recent.firstOrNull?.id != document.entryId) {
    lib.visit(document.entryId);
  }
  openPage(c, DocumentReader(document, page));
}

Future<int?> _choosePage(
  BuildContext c,
  LibraryDocument doc, [
  String query = '',
]) {
  return Navigator.of(c)
      .push<int>(MaterialPageRoute(builder: (_) => _PageIndex(doc, query)));
}

class DocumentActions extends StatelessWidget {
  const DocumentActions(this.doc, {super.key});
  final LibraryDocument doc;
  @override
  Widget build(BuildContext c) {
    final lib = LibraryScope.of(c);
    final resume = int.tryParse(lib.pref('page.${doc.id}', '1')) ?? 1;
    final page = resume.clamp(1, doc.count);
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 10),
      child: Surface(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('PDF   /   ${doc.count} PAGES', style: label(c)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                FilledButton.icon(
                  onPressed: () => readDocument(c, doc, page),
                  icon: const Icon(Icons.menu_book_outlined),
                  label: Text(page == 1 ? 'Read PDF' : 'Resume on page $page'),
                ),
                OutlinedButton.icon(
                  onPressed: () async {
                    final selected = await _choosePage(c, doc);
                    if (selected != null && c.mounted) {
                      readDocument(c, doc, selected);
                    }
                  },
                  icon: const Icon(Icons.manage_search),
                  label: const Text('Contents & search'),
                ),
                DownloadOriginal(doc),
                if (kIsWeb)
                  TextButton.icon(
                    onPressed: () => _original(c, doc, page),
                    icon: Icon(kIsWeb ? Icons.open_in_new : Icons.download),
                    label: Text(
                      kIsWeb ? 'Open original PDF' : 'Save original PDF',
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class DownloadOriginal extends StatelessWidget {
  const DownloadOriginal(this.doc, {super.key});
  final LibraryDocument doc;
  @override
  Widget build(BuildContext c) => TextButton.icon(
    icon: const Icon(Icons.download_outlined),
    label: const Text('Download Original PDF'),
    onPressed: () => _original(c, doc, 1, download: true),
  );
}

class DocumentLink extends StatelessWidget {
  const DocumentLink(this.doc, this.page, {super.key});
  final LibraryDocument doc;
  final int page;
  @override
  Widget build(BuildContext c) {
    final entry = LibraryScope.of(c).entry(doc.entryId);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Surface(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            ListTile(
              leading: const Icon(Icons.picture_as_pdf_outlined),
              title: Text(entry.title),
              subtitle: Text(
                '${entry.evidence} · Open page $page of ${doc.count}',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => readDocument(c, doc, page),
            ),
            DownloadOriginal(doc),
          ],
        ),
      ),
    );
  }
}

class _PageIndex extends StatefulWidget {
  const _PageIndex(this.doc, this.initial);
  final LibraryDocument doc;
  final String initial;
  @override
  State<_PageIndex> createState() => _PageIndexState();
}

class _PageIndexState extends State<_PageIndex> {
  late final search = TextEditingController(text: widget.initial);
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) {
    final doc = widget.doc, q = normalize(search.text);
    final pages = q.isEmpty
        ? List.generate(doc.count, (i) => i + 1)
        : doc.findPages(q);
    return PageBody(
      narrow: true,
      children: [
        const BackLink(),
        PageHeading(
          LibraryScope.of(c).entry(doc.entryId).title,
          overline: 'PDF  /  CONTENTS',
        ),
        TextField(
          controller: search,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search),
            labelText: 'Search this PDF',
            suffixIcon: search.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    icon: const Icon(Icons.close),
                    onPressed: () => setState(search.clear),
                  ),
          ),
        ),
        SectionTitle(
          q.isEmpty
              ? 'Pages (${doc.count})'
              : 'Matching pages (${pages.length})',
        ),
        if (pages.isEmpty)
          const Text(
            'Try a shorter phrase or a verse reference. Text inside images may be missing.',
          ),
        for (final page in pages) ...[
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Text('$page', style: serif(c, 21)),
            title: Text(doc.heading(page)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(c).pop(page),
          ),
          const Divider(height: 1),
        ],
      ],
    );
  }
}

/// Return one group per PDF so common words do not swamp the study results.
List<Widget> documentMatches(BuildContext c, String query) {
  if (normalize(query).length < 2) return const [];
  final lib = LibraryScope.of(c);
  final results = <Widget>[];
  for (final doc in lib.documents) {
    final hits = doc.findPages(query);
    if (hits.isEmpty) continue;
    final entry = lib.entry(doc.entryId);
    final matches = hits.length == 1
        ? 'Open page ${hits.first}'
        : '${hits.length} matching pages';
    results.add(
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Surface(
          padding: EdgeInsets.zero,
          child: ListTile(
            leading: const Icon(Icons.picture_as_pdf_outlined),
            title: Text(entry.title),
            subtitle: Text('$matches · ${entry.evidence}'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final page = hits.length == 1
                  ? hits.first
                  : await _choosePage(c, doc, query);
              if (page != null && c.mounted) readDocument(c, doc, page);
            },
          ),
        ),
      ),
    );
  }
  return results.isEmpty
      ? const []
      : [const SectionTitle('Inside PDFs'), ...results];
}

class DocumentReader extends StatefulWidget {
  const DocumentReader(this.doc, this.initial, {super.key});
  final LibraryDocument doc;
  final int initial;
  @override
  State<DocumentReader> createState() => _DocumentReaderState();
}

class _DocumentReaderState extends State<DocumentReader> {
  late int page = widget.initial;
  bool showText = false;
  final zoom = TransformationController();
  final viewport = GlobalKey();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) remember();
    });
  }

  @override
  void dispose() {
    zoom.dispose();
    super.dispose();
  }

  void remember() {
    final lib = LibraryScope.of(context);
    final key = 'page.${widget.doc.id}';
    if (lib.pref(key, '1') != '$page') lib.setPref(key, '$page');
  }

  void go(int next) {
    zoom.value = Matrix4.identity();
    setState(() => page = next);
    remember();
  }

  Future<void> choose() async {
    final next = await _choosePage(context, widget.doc);
    if (mounted && next != null) go(next);
  }

  @override
  Widget build(BuildContext c) {
    final doc = widget.doc, lib = LibraryScope.of(c);
    final title = lib.entry(doc.entryId).title;
    final text = doc.text[page - 1].isEmpty
        ? 'No selectable text on this page.'
        : doc.text[page - 1];
    return Material(
      color: Theme.of(c).scaffoldBackgroundColor,
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'Back',
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.of(c).maybePop(),
              ),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: serif(c, 18),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Contents & search',
                icon: const Icon(Icons.manage_search),
                onPressed: choose,
              ),
              IconButton(
                tooltip: showText ? 'Show page' : 'Show extracted text',
                icon: Icon(showText ? Icons.image_outlined : Icons.text_fields),
                onPressed: () => setState(() => showText = !showText),
              ),
              IconButton(
                tooltip: kIsWeb ? 'Open original PDF' : 'Save original PDF',
                icon: Icon(kIsWeb ? Icons.open_in_new : Icons.download),
                onPressed: () => _original(c, doc, page),
              ),
            ],
          ),
          Expanded(
            child: showText
                ? ListView(
                    key: ValueKey(page),
                    padding: const EdgeInsets.all(20),
                    children: [
                      const Text(
                        'Extracted text may omit images or change the reading order. Check the original page before quoting.',
                      ),
                      const Divider(height: 30),
                      Semantics(
                        container: true,
                        label: text,
                        excludeSemantics: true,
                        child: SelectionArea(
                          child: Text(
                            text,
                            style: const TextStyle(fontSize: 17, height: 1.6),
                          ),
                        ),
                      ),
                    ],
                  )
                : InteractiveViewer(
                    key: viewport,
                    transformationController: zoom,
                    maxScale: 6,
                    child: SizedBox.expand(
                      child: Image.asset(
                        doc.image(page),
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.medium,
                        semanticLabel:
                            'Page $page. ${doc.heading(page)}. Use Show extracted text to read this page.',
                        errorBuilder: (_, _, _) => const Center(
                          child: Text(
                            'Page unavailable. Try the text view or original PDF.',
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                tooltip: 'Previous page',
                onPressed: page > 1 ? () => go(page - 1) : null,
                icon: const Icon(Icons.chevron_left),
              ),
              Flexible(
                child: TextButton(
                  onPressed: choose,
                  child: Semantics(
                    liveRegion: true,
                    child: Text('Page $page of ${doc.count}'),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Next page',
                onPressed: page < doc.count ? () => go(page + 1) : null,
                icon: const Icon(Icons.chevron_right),
              ),
              if (!showText) ...[
                IconButton(
                  tooltip: 'Zoom in',
                  onPressed: () {
                    final next = (zoom.value.getMaxScaleOnAxis() * 1.5).clamp(
                      1.0,
                      6.0,
                    );
                    final center = viewport.currentContext!.size!.center(
                      Offset.zero,
                    );
                    final focus = zoom.toScene(center);
                    zoom.value = Matrix4.diagonal3Values(next, next, 1)
                      ..setTranslationRaw(
                        center.dx - focus.dx * next,
                        center.dy - focus.dy * next,
                        0,
                      );
                  },
                  icon: const Icon(Icons.zoom_in),
                ),
                IconButton(
                  tooltip: 'Fit page',
                  onPressed: () => zoom.value = Matrix4.identity(),
                  icon: const Icon(Icons.fit_screen),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
