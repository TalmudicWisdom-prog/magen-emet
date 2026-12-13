import 'dart:convert';

import 'package:sqlite3/common.dart';
import 'package:unorm_dart/unorm_dart.dart' as unicode;

String normalize(String value) {
  final plain = unicode
      .nfd(value.toLowerCase())
      .replaceAll(RegExp(r'\p{M}+', unicode: true), '');
  return plain
      .replaceAllMapped(
        RegExp(r'\b(isa|gen|matt?|lk|jn)\.?\s*(?=\d)'),
        (m) =>
            '${const {'isa': 'isaiah', 'gen': 'genesis', 'mat': 'matthew', 'matt': 'matthew', 'lk': 'luke', 'jn': 'john'}[m[1]]} ',
      )
      .replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ')
      .trim();
}

bool ensureFts(CommonDatabase db) {
  try {
    db.execute(
      'CREATE VIRTUAL TABLE IF NOT EXISTS search_fts USING fts5(entry UNINDEXED, body)',
    );
    db.select('SELECT entry FROM search_fts LIMIT 0');
    return true;
  } on SqliteException catch (error) {
    if (!error.message.contains('no such module')) rethrow;
    return false;
  }
}

void indexLibrary(CommonDatabase db, bool fts) {
  db.execute(
    "INSERT INTO settings VALUES ('fts_dirty',?) ON CONFLICT(id) DO UPDATE SET value=excluded.value",
    [fts ? '0' : '1'],
  );
  db.execute('DELETE FROM search_documents');
  if (fts) db.execute('DELETE FROM search_fts');
  final extra = <String, List<String>>{};
  for (final r in db.select(
    'SELECT r.entry, e.title, e.fields FROM entry_refs r JOIN entities e ON e.id=r.entity',
  )) {
    (extra[r['entry']] ??= []).addAll([
      r['title'],
      ...(jsonDecode(r['fields']) as Map).values.cast<String>(),
    ]);
  }
  for (final r in db.select('SELECT entry,tag FROM entry_tags')) {
    (extra[r['entry']] ??= []).add(r['tag']);
  }
  for (final r in db.select(
    'SELECT e.*, c.title AS cat,m.title AS module FROM entries e JOIN categories c ON c.id=e.category JOIN modules m ON m.id=c.module',
  )) {
    final body = normalize(
      [
        r['title'],
        r['summary'],
        r['cat'],
        r['module'],
        ...(jsonDecode(r['fields']) as Map).values,
        ...?extra[r['id']],
      ].join(' '),
    );
    db.execute('INSERT INTO search_documents VALUES (?,?)', [r['id'], body]);
    if (fts) db.execute('INSERT INTO search_fts VALUES (?,?)', [r['id'], body]);
  }
}

List<String> termsFor(String input) {
  const skip = {
    'a',
    'an',
    'is',
    'it',
    'does',
    'did',
    'in',
    'the',
    'of',
    'and',
    'to',
    'how',
    'what',
    'why',
    'are',
    'do',
    'that',
    'about',
    'say',
    'says',
    'can',
    'i',
    'as',
    'for',
    'by',
    'was',
    'with',
  };
  final words = normalize(input).split(' ').where((x) => x.isNotEmpty).toSet();
  final terms = words.where((x) => !skip.contains(x)).toList();
  return (terms.isEmpty ? words : terms).take(32).toList();
}
