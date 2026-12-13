import 'package:material_ui/material_ui.dart';

import '../core/data/library.dart';
import '../core/design/components.dart';
import '../core/design/theme.dart';
import '../features/library/home_screen.dart';
import '../features/search/search_screen.dart';
import '../features/debate/debate_screen.dart';
import '../features/personal/saved_screen.dart';
import '../features/settings/settings_screen.dart';
import 'scope.dart';
import 'tutorial.dart';
import '../core/platform/open_database.dart';
import '../features/library/module_screen.dart';
import 'strings.dart';

class MagenApp extends StatelessWidget {
  const MagenApp(this.library, {super.key});
  final Library library;
  @override
  Widget build(BuildContext c) => LibraryScope(
    library: library,
    child: ListenableBuilder(
      listenable: library,
      builder: (c, _) => MaterialApp(
        title: 'Magen Emet',
        debugShowCheckedModeBanner: false,
        theme: libraryTheme(Brightness.light),
        darkTheme: libraryTheme(Brightness.dark),
        themeMode: switch (library.pref('theme', 'System')) {
          'Light' => ThemeMode.light,
          'Dark' => ThemeMode.dark,
          _ => ThemeMode.system,
        },
        supportedLocales: const [Locale('en')],
        localizationsDelegates: const [
          LibraryStrings.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        builder: (context, child) {
          final media = MediaQuery.of(context);
          final factor = double.tryParse(library.pref('scale', '1.0')) ?? 1;
          return MediaQuery(
            data: media.copyWith(
              textScaler: _ScaledText(media.textScaler, factor),
            ),
            child: child!,
          );
        },
        home: const _Shell(),
      ),
    ),
  );
}

class _ScaledText extends TextScaler {
  const _ScaledText(this.os, this.factor);
  final TextScaler os;
  final double factor;
  @override
  double scale(double size) => os.scale(size) * factor;
  @override
  double get textScaleFactor => scale(1);
  @override
  bool operator ==(Object other) =>
      other is _ScaledText && other.os == os && other.factor == factor;
  @override
  int get hashCode => Object.hash(os, factor);
}

const tabIcons = [
  Icons.home_outlined,
  Icons.search,
  Icons.forum_outlined,
  Icons.bookmark_border,
  Icons.settings_outlined,
];
const activeIcons = [
  Icons.home_rounded,
  Icons.search,
  Icons.forum_rounded,
  Icons.bookmark,
  Icons.settings,
];

class _Shell extends StatefulWidget {
  const _Shell();
  @override
  State<_Shell> createState() => _ShellState();
}

class _ShellState extends State<_Shell> {
  final keys = List.generate(5, (_) => GlobalKey<NavigatorState>());
  late int tab;
  @override
  void initState() {
    super.initState();
    tab = 0;
  }

  int? step;
  Future<void> tour(int next) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final end = next < 0 || next >= tips.length;
    if (end) {
      LibraryScope.of(context)
          .setPref('tutorial', next < 0 ? 'skipped' : 'completed');
      try {
        await flushLibrary();
      } catch (_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Could not save your tour preference. Check available storage.',
              ),
            ),
          );
        }
      }
      if (!mounted) return;
    }
    setState(() => step = end ? null : next);
  }

  bool initialized = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!initialized) {
      initialized = true;
      if (LibraryScope.of(context).pref('tutorial', '').isEmpty) step = 0;
      tab = (int.tryParse(LibraryScope.of(context).pref('tab', '0')) ?? 0)
          .clamp(0, 4);
    }
  }

  void select(int i) {
    FocusManager.instance.primaryFocus?.unfocus();
    if (step != null) tour(-1);
    if (tab == i) {
      keys[i].currentState?.popUntil((r) => r.isFirst);
      return;
    }
    setState(() => tab = i);
    LibraryScope.of(context).setPref('tab', '$i');
  }

  @override
  Widget build(BuildContext c) {
    final scheme = Theme.of(c).colorScheme;
    final pages = [
      HomeScreen(switchTab: select),
      const SearchScreen(),
      const DebateScreen(),
      const SavedScreen(),
      SettingsScreen(replay: () => tour(0)),
    ];
    final viewing = step;
    final selected = viewing == null ? tab : [0, 0, 1, 2, 3][viewing];
    return DisplayFeatureSubScreen(
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              if (viewing != null)
                TourBar(viewing, tour)
              else
                _Masthead(onHome: () => select(0), onSettings: () => select(4)),
              Expanded(
                child: Semantics(
                  container: true,
                  explicitChildNodes: true,
                  child: IndexedStack(
                    index: viewing == null ? tab : 5,
                    children: [
                      for (var i = 0; i < 5; i++)
                        NavigatorPopHandler<Object?>(
                          enabled: viewing == null && tab == i,
                          onPopWithResult: (_) {
                            if (viewing == null && tab == i) {
                              keys[i].currentState?.maybePop();
                            }
                          },
                          child: Navigator(
                            key: keys[i],
                            onGenerateRoute: (_) => MaterialPageRoute<void>(
                              builder: (_) => pages[i],
                            ),
                          ),
                        ),
                      if (viewing != null)
                        Navigator(
                          key: ValueKey(viewing),
                          onGenerateRoute: (_) => MaterialPageRoute<void>(
                            builder: (c) => switch (viewing) {
                              1 => ModuleScreen(
                                LibraryScope.of(c).modules.first,
                                guided: true,
                              ),
                              2 => const SearchScreen(guided: true),
                              3 => const DebateScreen(guided: true),
                              4 => const SavedScreen(guided: true),
                              _ => HomeScreen(switchTab: select),
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: DecoratedBox(
          decoration: BoxDecoration(
            color: scheme.surface,
            border: Border(top: BorderSide(color: scheme.outlineVariant)),
          ),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: NavigationBar(
                height: 68,
                selectedIndex: selected,
                onDestinationSelected: select,
                destinations: [
                  for (var i = 0; i < 5; i++)
                    NavigationDestination(
                      icon: Icon(tabIcons[i], size: 22),
                      selectedIcon: Icon(activeIcons[i], size: 22),
                      label: LibraryStrings.of(c).destinations[i],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Masthead extends StatelessWidget {
  const _Masthead({required this.onHome, required this.onSettings});
  final VoidCallback onHome, onSettings;
  @override
  Widget build(BuildContext c) {
    final s = Theme.of(c).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: s.surface,
        border: Border(bottom: BorderSide(color: s.outlineVariant)),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: MediaQuery.sizeOf(c).width < 600 ? 16 : 40,
        vertical: 8,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: LibraryDesign.maxWidth),
          child: LayoutBuilder(
            builder: (c, b) {
              final scaled = MediaQuery.textScalerOf(c).scale(1);
              return Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: onHome,
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const ShieldMark(size: 39),
                            const SizedBox(width: 10),
                            Flexible(
                              child: Text(
                                'Magen Emet',
                                style: serif(c, 24),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (b.maxWidth > 540 && scaled < 1.5) ...[
                              const SizedBox(width: 12),
                              Container(
                                width: 1,
                                height: 20,
                                color: s.outlineVariant,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'מגן אמת',
                                textDirection: TextDirection.rtl,
                                style: TextStyle(
                                  fontFamily: 'Hebrew',
                                  color: s.onSurfaceVariant,
                                  fontSize: 18,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (b.maxWidth > 370 && scaled < 1.5)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: s.onSurface.withValues(alpha: .045),
                        border: Border.all(color: s.outlineVariant),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: Theme.of(c).brightness == Brightness.light
                                  ? const Color(0xff537555)
                                  : const Color(0xff9eca9e),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 7),
                          Text(
                            'Local library',
                            style: TextStyle(
                              color: s.onSurfaceVariant,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(width: 6),
                  IconButton(
                    tooltip: 'Workspace settings',
                    icon: const Icon(Icons.settings_outlined, size: 21),
                    onPressed: onSettings,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
