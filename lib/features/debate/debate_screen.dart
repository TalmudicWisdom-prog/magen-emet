import 'package:material_ui/material_ui.dart';

import '../../app/scope.dart';
import '../../core/design/components.dart';
import '../../core/design/theme.dart';
import '../research/entry_screen.dart';

class DebateScreen extends StatefulWidget {
  const DebateScreen({
    super.key,
    this.nested = false,
    this.initial = 'Quick responses',
  });
  final bool nested;
  final String initial;
  @override
  State<DebateScreen> createState() => _DebateScreenState();
}

class _DebateScreenState extends State<DebateScreen> {
  String query = '';
  late String mode = widget.initial == 'Academic responses'
      ? 'Academic response'
      : 'Quick response';
  @override
  Widget build(BuildContext c) {
    final lib = LibraryScope.of(c), results = lib.search(query, debate: true);
    final sizes = readingSizes.keys.toList();
    final size = sizes.indexOf(lib.pref('scale', '1.0'));
    return PageBody(
      narrow: true,
      storageKey: 'debate',
      children: [
        if (widget.nested) const BackLink(),
        const PageHeading(
          'Debate Toolkit',
          description:
              'Find a claim and bring its response and references into view.',
          overline: 'RESEARCH TOOLS',
        ),
        TextField(
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            labelText: 'Search claims',
            hintText: 'What does Isaiah 7:14 say?',
          ),
          onChanged: (q) => setState(() => query = q),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final v in ['Quick response', 'Academic response'])
              ChoiceChip(
                label: Text(v),
                selected: mode == v,
                onSelected: (_) => setState(() => mode = v),
              ),
            IconButton(
              tooltip: 'Decrease text size',
              onPressed: size > 0
                  ? () => lib.setPref('scale', sizes[size - 1])
                  : null,
              icon: const Icon(Icons.text_decrease),
            ),
            IconButton(
              tooltip: 'Increase text size',
              onPressed: size < sizes.length - 1
                  ? () => lib.setPref('scale', sizes[size + 1])
                  : null,
              icon: const Icon(Icons.text_increase),
            ),
          ],
        ),
        const SectionTitle('Claim responses'),
        for (final e in results)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Surface(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(e.kind.toUpperCase(), style: label(c)),
                  const SizedBox(height: 7),
                  Text(
                    e.fields['Original claim'] ?? e.title,
                    style: serif(c, 22),
                  ),
                  const SizedBox(height: 12),
                  fieldText(e.fields[mode] ?? e.summary),
                  if (citationText(lib.refs(e.id)) case final text
                      when text.isNotEmpty)
                    Tooltip(
                      message: 'Copy citations and references',
                      child: TextButton.icon(
                        onPressed: () => copyText(c, text, 'References'),
                        icon: const Icon(Icons.format_quote, size: 18),
                        label: Text(text.replaceAll('\n', ' · ')),
                      ),
                    ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    children: [
                      TextButton.icon(
                        onPressed: () => openEntry(c, e),
                        icon: const Icon(Icons.arrow_forward, size: 17),
                        label: const Text('Full entry'),
                      ),
                      IconButton(
                        tooltip: 'Copy response',
                        onPressed: () => copyText(
                          c,
                          e.fields[mode] ?? e.summary,
                          'Response',
                        ),
                        icon: const Icon(Icons.content_copy_outlined, size: 19),
                      ),
                      IconButton(
                        tooltip: 'Toggle bookmark',
                        onPressed: () => lib.toggle(e.id),
                        icon: Icon(
                          lib.marked(e.id)
                              ? Icons.bookmark
                              : Icons.bookmark_border,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        if (results.isEmpty)
          const EmptyState(
            'No matching claims',
            'Try a passage reference, a name, or fewer words.',
          ),
      ],
    );
  }
}
