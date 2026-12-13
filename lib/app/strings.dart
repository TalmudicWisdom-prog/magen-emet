import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Shared interface labels. Content and its stable identifiers are independent.
class LibraryStrings {
  const LibraryStrings();
  static const delegate = _StringsDelegate();
  static LibraryStrings of(BuildContext context) =>
      Localizations.of<LibraryStrings>(context, LibraryStrings)!;
  List<String> get destinations => const [
    'Home',
    'Search',
    'Debate',
    'Saved',
    'Settings',
  ];
  String get back => 'Back';
  String get homeSearch => 'Search the library…';
  String get libraryTitle => 'Research Library';
  String get directory => 'Module directory';
}

class _StringsDelegate extends LocalizationsDelegate<LibraryStrings> {
  const _StringsDelegate();
  @override
  bool isSupported(Locale locale) => locale.languageCode == 'en';
  @override
  Future<LibraryStrings> load(Locale locale) =>
      SynchronousFuture(const LibraryStrings());
  @override
  bool shouldReload(_StringsDelegate old) => false;
}
