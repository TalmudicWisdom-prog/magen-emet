import 'package:material_ui/material_ui.dart';

import '../../app/scope.dart';
import '../../app/strings.dart';
import '../../core/data/models.dart';
import '../../core/data/search_index.dart';
import '../../core/design/components.dart';
import '../../core/design/theme.dart';
import '../research/entry_screen.dart';
import '../scripture/reader_screen.dart';
import '../documents/document_reader.dart';
import 'module_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.switchTab});
  final ValueChanged<int> switchTab;
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final search = TextEditingController();
  String query = '', group = 'All subjects';
  bool list = false;
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) {
    final lib = LibraryScope.of(c), q = normalize(query);
    final modules = lib.modules
        .where(
          (m) =>
              (group == 'All subjects' || m.group == group) &&
              normalize(
                [
                  m.title,
                  m.description,
                  m.group,
                  ...m.categories.map((k) => k.title),
                ].join(' '),
              ).contains(q),
        )
        .toList();
    final entries = q.isEmpty ? <Entry>[] : lib.search(query);
    final pdfMatches = documentMatches(c, query);
    return PageBody(
      storageKey: 'home',
      lazy: q.isNotEmpty,
      children: [
        _Hero(
          controller: search,
          changed: (value) => setState(() => query = value),
        ),
        if (q.isNotEmpty) ...[
          for (final e in entries)
            if (lib.document(e.id) == null) ResearchPreview(e),
          for (final e in entries)
            if (lib.document(e.id) != null) EntryTile(e),
          ...pdfMatches,
        ],
        const SizedBox(height: 14),
        if (q.isEmpty)
          LayoutBuilder(
            builder: (c, b) {
              final wide = b.maxWidth >= 720;
              final quick = [
                _Shortcut(
                  Icons.menu_book_outlined,
                  'Scripture reader',
                  'Translations & original texts',
                  LibraryDesign.tones[0],
                  () => openPage(c, const ReaderScreen()),
                ),
                _Shortcut(
                  Icons.forum_outlined,
                  'Debate toolkit',
                  'Claims & quick responses',
                  LibraryDesign.tones[1],
                  () => widget.switchTab(2),
                ),
                _Shortcut(
                  Icons.bookmarks_outlined,
                  'Personal research',
                  'Bookmarks & notes',
                  LibraryDesign.tones[3],
                  () => widget.switchTab(3),
                ),
              ];
              if (wide) {
                return Row(
                  children: [
                    for (var i = 0; i < quick.length; i++) ...[
                      if (i > 0) const SizedBox(width: 12),
                      Expanded(child: quick[i]),
                    ],
                  ],
                );
              }
              return Surface(
                padding: EdgeInsets.zero,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final item in quick)
                      Expanded(
                        child: InkWell(
                          onTap: item.action,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 12,
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  item.icon,
                                  color: Theme.of(c).colorScheme.primary,
                                  size: 22,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  item.title,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        const SizedBox(height: 28),
        LayoutBuilder(
          builder: (c, b) {
            final head = Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Semantics(
                    header: true,
                    child: Text(
                      LibraryStrings.of(c).directory,
                      style: serif(c, 29),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(c).colorScheme.onSurface
                        .withValues(alpha: .065),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${modules.length}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            );
            final actions = Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                PopupMenuButton<String>(
                  tooltip: 'Filter by subject',
                  initialValue: group,
                  onSelected: (v) => setState(() => group = v),
                  itemBuilder: (_) => [
                    for (final g in [
                      'All subjects',
                      ...lib.modules.map((m) => m.group).toSet(),
                    ])
                      CheckedPopupMenuItem(
                        value: g,
                        checked: g == group,
                        child: Text(g),
                      ),
                  ],
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 48),
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.tune_rounded, size: 17),
                        const SizedBox(width: 7),
                        Text(group),
                        const Icon(Icons.expand_more, size: 16),
                      ],
                    ),
                  ),
                ),
                IconButton.outlined(
                  tooltip: list ? 'Show grid' : 'Show list',
                  onPressed: () => setState(() => list = !list),
                  icon: Icon(
                    list ? Icons.grid_view : Icons.view_agenda_outlined,
                    size: 18,
                  ),
                ),
              ],
            );
            return b.maxWidth < 570 ||
                    MediaQuery.textScalerOf(c).scale(1) > 1.35
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [head, actions],
                  )
                : Row(
                    children: [
                      Expanded(child: head),
                      actions,
                    ],
                  );
          },
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (c, b) {
            final n = list
                ? 1
                : b.maxWidth >= 930
                ? 3
                : b.maxWidth >= 590
                ? 2
                : 1;
            final width = (b.maxWidth - 14 * (n - 1)) / n;
            return Wrap(
              spacing: 14,
              runSpacing: 14,
              children: [
                for (final m in modules)
                  SizedBox(
                    width: width,
                    child: _ModuleCard(m, compact: list),
                  ),
              ],
            );
          },
        ),
        if (modules.isEmpty && entries.isEmpty && pdfMatches.isEmpty)
          const EmptyState('No matches', 'Try another subject or search term.'),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.controller, required this.changed});
  final TextEditingController controller;
  final ValueChanged<String> changed;
  @override
  Widget build(BuildContext c) => LayoutBuilder(
    builder: (c, b) {
      final wide = b.maxWidth >= 680, small = b.maxWidth < 440;
      return Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(17),
          gradient: const LinearGradient(
            colors: [Color(0xff172d3f), Color(0xff1e384a), Color(0xff294554)],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: 0,
              bottom: 0,
              right: wide ? -10 : -76,
              width: b.maxWidth * (wide ? 0.51 : 0.95),
              child: ExcludeSemantics(
                child: Opacity(
                  opacity: wide ? 1 : .26,
                  child: Image.asset('assets/art/folio.png', fit: BoxFit.cover),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: wide ? 36 : 22,
                vertical: wide ? 26 : 24,
              ),
              child: SizedBox(
                width: wide ? b.maxWidth * .50 : double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 24,
                          height: 1.5,
                          color: LibraryDesign.gold,
                        ),
                        const SizedBox(width: 9),
                        Flexible(
                          child: Text(
                            'MAGEN EMET  /  מגן אמת',
                            style: label(c, color: const Color(0xffe4c897))
                                .copyWith(
                                  fontFamilyFallback: ['Hebrew', 'Aramaic'],
                                ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 11),
                    Text(
                      LibraryStrings.of(c).libraryTitle,
                      style: serif(
                        c,
                        wide
                            ? 46
                            : small
                            ? 34
                            : 42,
                        color: const Color(0xfffff7e7),
                      ),
                    ),
                    const SizedBox(height: 7),
                    const Text(
                      'Jewish Scriptural Defense & Historical Research',
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xffd8dfdf),
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Theme(
                      data: libraryTheme(Brightness.light),
                      child: TextField(
                        controller: controller,
                        onChanged: changed,
                        textInputAction: TextInputAction.search,
                        style: const TextStyle(
                          color: LibraryDesign.navy,
                          fontSize: 14,
                        ),
                        decoration: InputDecoration(
                          hintText: LibraryStrings.of(c).homeSearch,
                          hintStyle: const TextStyle(
                            color: LibraryDesign.muted,
                            fontSize: 14,
                          ),
                          prefixIcon: const Icon(
                            Icons.search,
                            size: 21,
                            color: LibraryDesign.muted,
                          ),
                          suffixIcon: controller.text.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: 'Clear search',
                                  icon: const Icon(Icons.close, size: 19),
                                  onPressed: () {
                                    controller.clear();
                                    changed('');
                                  },
                                ),
                          filled: true,
                          fillColor: const Color(0xfffcfbf6),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 14,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _Shortcut extends StatelessWidget {
  const _Shortcut(this.icon, this.title, this.sub, this.tone, this.action);
  final IconData icon;
  final String title, sub;
  final Color tone;
  final VoidCallback action;
  @override
  Widget build(BuildContext c) => Surface(
    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
    onTap: action,
    child: Row(
      children: [
        SymbolTile(icon, tone, size: 40),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                sub,
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(c).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const Icon(Icons.arrow_forward, size: 16),
      ],
    ),
  );
}

class _ModuleCard extends StatelessWidget {
  const _ModuleCard(this.m, {required this.compact});
  final ResearchModule m;
  final bool compact;
  @override
  Widget build(BuildContext c) {
    final idx = int.parse(m.number) - 1,
        tone = LibraryDesign.tones[idx % LibraryDesign.tones.length],
        s = Theme.of(c).colorScheme;
    void open() => openPage(c, ModuleScreen(m));
    if (compact) {
      return Surface(
        onTap: open,
        child: Row(
          children: [
            SymbolTile(moduleIcons[idx], tone),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('MODULE ${m.number}', style: label(c)),
                  Text(m.title, style: serif(c, 21)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      );
    }
    return Surface(
      onTap: open,
      padding: const EdgeInsets.fromLTRB(19, 17, 19, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SymbolTile(moduleIcons[idx], tone),
              const Spacer(),
              Text(
                'MODULE ${m.number}',
                style: label(c).copyWith(fontSize: 10),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Text(m.title, style: serif(c, 22)),
          const SizedBox(height: 7),
          Text(
            m.description,
            style: TextStyle(
              fontSize: 13,
              height: 1.5,
              color: s.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          Divider(height: 1, color: s.outlineVariant),
          const SizedBox(height: 9),
          Row(
            children: [
              Icon(
                Icons.folder_open_outlined,
                size: 14,
                color: s.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${m.categories.length} categories',
                  style: TextStyle(fontSize: 11.5, color: s.onSurfaceVariant),
                ),
              ),
              Icon(Icons.arrow_forward, size: 16, color: s.primary),
            ],
          ),
        ],
      ),
    );
  }
}
