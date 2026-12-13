import 'package:material_ui/material_ui.dart';

const readingSizes = {
  '0.9': 'Compact · 90%',
  '1.0': 'Standard · 100%',
  '1.15': 'Large · 115%',
  '1.3': 'Larger · 130%',
  '1.5': 'Largest · 150%',
};

abstract final class LibraryDesign {
  static const navy = Color(0xff192e40),
      navyDeep = Color(0xff142939),
      gold = Color(0xffc4a26b),
      ivory = Color(0xfff8f7f2);
  static const edge = Color(0xffdeddd4), muted = Color(0xff626963);
  static const double radius = 14, gap = 16, maxWidth = 1240;
  static const tones = [
    Color(0xff3b6373),
    Color(0xff94713d),
    Color(0xff725778),
    Color(0xff4c7567),
    Color(0xff876551),
    Color(0xff576489),
  ];
}

ThemeData libraryTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: LibraryDesign.navy,
        brightness: brightness,
      ).copyWith(
        primary: dark ? const Color(0xffb4cfe1) : LibraryDesign.navy,
        surface: dark ? const Color(0xff1c292e) : const Color(0xfffffefa),
        onSurface: dark ? const Color(0xfff0f0e9) : const Color(0xff1f3442),
        onSurfaceVariant: dark ? const Color(0xffbec7c5) : LibraryDesign.muted,
        outlineVariant: dark ? const Color(0xff435053) : LibraryDesign.edge,
      );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    brightness: brightness,
    fontFamily: 'LibrarySans',
    fontFamilyFallback: const ['Hebrew', 'Aramaic'],
    scaffoldBackgroundColor: dark
        ? const Color(0xff142024)
        : LibraryDesign.ivory,
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surface,
      indicatorColor: dark ? const Color(0xff38494c) : const Color(0xffe8e7db),
      labelTextStyle: WidgetStatePropertyAll(
        TextStyle(
          fontFamily: 'LibrarySans',
          fontSize: 12,
          color: scheme.onSurface,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
    ),
  );
}

TextStyle serif(BuildContext c, double size, {Color? color}) => TextStyle(
  fontFamily: 'LibrarySerif',
  fontFamilyFallback: const ['Hebrew', 'Aramaic'],
  fontSize: size,
  height: 1.15,
  color: color ?? Theme.of(c).colorScheme.onSurface,
  letterSpacing: -size * .025,
);
TextStyle label(BuildContext c, {Color? color}) => TextStyle(
  fontSize: 10.5,
  fontWeight: FontWeight.bold,
  letterSpacing: 1.55,
  color: color ?? Theme.of(c).colorScheme.onSurfaceVariant,
);
const moduleIcons = [
  Icons.difference_outlined,
  Icons.compare_arrows_rounded,
  Icons.auto_awesome_outlined,
  Icons.translate_rounded,
  Icons.groups_2_outlined,
  Icons.account_balance_outlined,
  Icons.hub_outlined,
  Icons.timeline_rounded,
  Icons.description_outlined,
  Icons.architecture_outlined,
  Icons.account_tree_outlined,
  Icons.menu_book_outlined,
  Icons.forum_outlined,
  Icons.local_library_outlined,
  Icons.bookmarks_outlined,
];
