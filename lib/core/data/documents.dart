import 'dart:convert';

import 'package:flutter/services.dart';

import 'models.dart';
import 'search_index.dart';

/// Only release assets can provide file paths. Imported JSON stays data-only.
class LibraryDocument {
  LibraryDocument(Json metadata, List<dynamic> pages)
    : id = metadata['id'],
      file = metadata['file'],
      locations = List<String>.from(metadata['locations']),
      links = Map<String, int>.from(metadata['links']),
      sections = [
        for (final s in metadata['sections'])
          (page: s['page'] as int, title: s['title'] as String),
      ],
      text = List<String>.from(pages) {
    if (text.length != metadata['pages'] ||
        [
          ...links.values,
          ...sections.map((s) => s.page),
        ].any((page) => page < 1 || page > text.length)) {
      throw FormatException('Invalid page references in $id');
    }
  }

  final String id, file;
  final List<String> locations, text;
  final Map<String, int> links;
  final List<({int page, String title})> sections;
  String get entryId => 'document.$id';
  String get asset => 'assets/papers/$file';
  int get count => text.length;
  String image(int page) => 'assets/pages/$id-$page.webp';
  bool appearsIn(String module, String? category) =>
      locations.contains(module) ||
      (category == null
          ? locations.any((v) => v.startsWith('$module.'))
          : locations.contains(category));

  String heading(int page) {
    final names = sections.where((s) => s.page == page).map((s) => s.title);
    if (names.isNotEmpty) return names.join('\n');
    return sections.lastWhere((s) => s.page < page).title;
  }

  late final _index = [
    for (var i = 0; i < count; i++)
      normalize(
        [
          text[i],
          ...sections.where((s) => s.page == i + 1).map((s) => s.title),
        ].join(' '),
      ),
  ];

  List<int> findPages(String query) {
    final phrase = normalize(query);
    if (phrase.isEmpty) return const [];
    // Require a number boundary so Matthew 1:1 does not match Matthew 1:16.
    final end = RegExp(r'\d$').hasMatch(phrase) ? r'(?!\d)' : '';
    final match = RegExp('(?:^| )${RegExp.escape(phrase)}$end');
    return [
      for (var i = 0; i < count; i++)
        if (match.hasMatch(_index[i])) i + 1,
    ];
  }

  static Future<List<LibraryDocument>> load() async {
    final metadata = jsonDecode(
      await rootBundle.loadString('assets/content/documents.json'),
    ) as List;
    final pages = jsonDecode(
      await rootBundle.loadString('assets/content/page_text.json'),
    ) as Json;
    return [for (final d in metadata) LibraryDocument(d, pages[d['id']])];
  }
}
