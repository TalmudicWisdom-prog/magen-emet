import 'package:material_ui/material_ui.dart';

import '../../app/scope.dart';
import '../../core/design/components.dart';
import '../../core/design/theme.dart';
import '../evidence/evidence_card.dart';

class DebateScreen extends StatefulWidget {
  const DebateScreen({
    super.key,
    this.nested = false,
    this.guided = false,
    this.initial = 'Quick responses',
  });
  final bool nested, guided;
  final String initial;
  @override
  State<DebateScreen> createState() => _DebateScreenState();
}

class _DebateScreenState extends State<DebateScreen> {
  late String query = widget.guided ? 'Matthew 1:16' : '';
  late final ctrl = TextEditingController(text: query);
  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  late String mode = widget.initial == 'Academic responses'
      ? 'Academic response'
      : 'Quick response';
  @override
  Widget build(BuildContext c) {
    final lib = LibraryScope.of(c);
    final recent = lib.recent
        .where((e) => lib.document(e.id) == null)
        .take(4)
        .toList();
    final results = query.trim().isNotEmpty
        ? lib
              .search(query, debate: true)
              .where((e) => lib.document(e.id) == null)
              .toList()
        : [
            ...recent,
            for (final id in [
              'nt.001',
              'study.isaiah',
              'nt.050',
              'study.josephus',
            ])
              if (!recent.any((e) => e.id == id)) lib.entry(id),
          ];
    final sizes = readingSizes.keys.toList();
    final size = sizes.indexOf(lib.pref('scale', '1.0'));
    return PageBody(
      narrow: true,
      storageKey: 'debate',
      lazy: true,
      children: [
        if (widget.nested) const BackLink(),
        if (!widget.guided)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text('Debate Toolkit', style: serif(c, 28)),
          ),
        TextField(
          controller: ctrl,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search),
            labelText: 'Search claims',
            hintText: 'Who was Joseph’s father?',
            suffixIcon: query.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      ctrl.clear();
                      setState(() => query = '');
                    },
                  ),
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
        if (recent.isNotEmpty && query.isEmpty)
          const SectionTitle('Recent research first')
        else
          const SizedBox(height: 10),
        for (final e in results)
          EvidenceCard(
            e,
            key: ValueKey(e.id),
            debate: true,
            academic: mode == 'Academic response',
            guided: widget.guided,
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
