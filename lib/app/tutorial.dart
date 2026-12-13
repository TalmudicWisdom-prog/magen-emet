import 'package:material_ui/material_ui.dart';

import '../core/design/theme.dart';
import 'scope.dart';

const tips = [
  (
    'Welcome to Magen Emet',
    'Explore a free Jewish library for scriptural defense and historical research. This short tour uses real entries.',
  ),
  (
    'Browse research',
    'You’re in New Testament Contradictions. Tap Genealogical contradictions. Compare Jacob and Heli in the highlighted passages, then try a full chapter.',
  ),
  (
    'Find evidence',
    'Search already shows Matthew 1:16. Try a topic or ask “Who was Joseph’s father?” Tap a result to study it.',
  ),
  (
    'Use Debate live',
    'Read the short answer first. Try Copy references or Copy response. The verses and alternative readings are here too. Tap the bookmark to save this comparison.',
  ),
  (
    'Save and revisit',
    'Find bookmarks, notes and recent reading in Saved. Try saving the example here if you missed it. Everything stays on this device.',
  ),
];

class TourTarget extends StatelessWidget {
  const TourTarget(this.child, {super.key, this.active = true});
  final Widget child;
  final bool active;
  @override
  Widget build(BuildContext c) => !active
      ? child
      : Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: LibraryDesign.gold, width: 3),
          ),
          padding: const EdgeInsets.all(4),
          child: child,
        );
}

class TourBar extends StatelessWidget {
  const TourBar(this.step, this.move, {super.key});
  final int step;
  final ValueChanged<int> move;
  @override
  Widget build(BuildContext c) {
    final (title, body) = tips[step];
    final lib = LibraryScope.of(c);
    final scheme = Theme.of(c).colorScheme;
    return Material(
      color: Theme.of(c).brightness == Brightness.dark
          ? LibraryDesign.navy
          : const Color(0xfffff6df),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 880,
            maxHeight: MediaQuery.sizeOf(c).height * .38,
          ),
          child: SingleChildScrollView(
            key: ValueKey(step),
            padding: const EdgeInsets.fromLTRB(16, 9, 16, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LinearProgressIndicator(
                  value: (step + 1) / tips.length,
                  semanticsLabel: 'Tutorial progress',
                ),
                const SizedBox(height: 6),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    '${step + 1} of 5   $title',
                    style: TextStyle(
                      color: scheme.onSurface,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  body,
                  style: TextStyle(color: scheme.onSurface, height: 1.35),
                ),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    TextButton(
                      onPressed: () => move(-1),
                      child: const Text('Skip tutorial'),
                    ),
                    if (step > 0)
                      TextButton(
                        onPressed: () => move(step - 1),
                        child: const Text('Back'),
                      ),
                    if (step == 4 && !lib.marked('nt.001'))
                      TextButton.icon(
                        onPressed: () => lib.toggle('nt.001'),
                        icon: const Icon(Icons.bookmark_add_outlined),
                        label: const Text('Save example'),
                      ),
                    FilledButton(
                      onPressed: () => move(step + 1),
                      child: Text(step == 4 ? 'Finish' : 'Next'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
