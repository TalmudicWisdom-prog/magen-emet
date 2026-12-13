import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:sqlite3/common.dart';

import 'content_import.dart';
import 'documents.dart';
import 'models.dart';
import 'schema.dart';
import 'search_index.dart';

class Library extends ChangeNotifier {
  Library(
    this.db,
    this.modules, {
    bool enableFts = true,
    this.documents = const [],
  }) {
    migrate(db);
    fts = enableFts && ensureFts(db);
    transaction(db, () {
      for (final m in modules) {
        db.execute(
          'INSERT INTO modules VALUES (?,?) ON CONFLICT(id) DO UPDATE SET title=excluded.title',
          [m.id, m.title],
        );
        for (final c in m.categories) {
          db.execute(
            'INSERT INTO categories VALUES (?,?,?) ON CONFLICT(id) DO UPDATE SET title=excluded.title,module=excluded.module',
            [c.id, m.id, c.title],
          );
        }
      }
      final count = db.select('SELECT count(*) AS n FROM entries').first['n'];
      final documents = db
          .select('SELECT count(*) AS n FROM search_documents')
          .first['n'];
      final staleFts =
          fts &&
          (pref('fts_dirty', '0') == '1' ||
              db.select('SELECT count(*) AS n FROM search_fts').first['n'] !=
                  count);
      if (documents != count || staleFts) {
        indexLibrary(db, fts);
      }
    });
  }
  final CommonDatabase db;
  final List<ResearchModule> modules;
  final List<LibraryDocument> documents;
  LibraryDocument? document(String entryId) =>
      documents.where((d) => d.entryId == entryId).firstOrNull;
  late final bool fts;
  static Future<Library> load(CommonDatabase db) async {
    final raw = jsonDecode(
      await rootBundle.loadString('assets/content/modules.json'),
    ) as List;
    final library = Library(
      db,
      raw.map((m) => ResearchModule(m)).toList(),
      documents: await LibraryDocument.load(),
    );
    final seed = await rootBundle.loadString('assets/content/starter.json');
    final version = db.select(
      "SELECT version FROM content_versions WHERE id='magen.starter'",
    );
    if (version.isEmpty ||
        version.first['version'] <
            (jsonDecode(seed)['packages'][0]['version'] as int)) {
      library.importJson(seed);
    }
    return library;
  }

  int importJson(String text) {
    final n = ContentImporter(db, fts).apply(text);
    _verses = null;
    _entityText = null;
    _rank.clear();
    notifyListeners();
    return n;
  }

  String exportJson() => const JsonEncoder.withIndent('  ').convert({
    'format': 1,
    'packages': [
      for (final r in db.select(
        'SELECT package FROM content_versions ORDER BY id',
      ))
        jsonDecode(r['package']),
    ],
  });
  List<Entry> entries(String sql, [List<Object?> args = const []]) =>
      db.select(sql, args).map((r) => Entry(r)).toList();
  Entry entry(String id) =>
      entries('SELECT * FROM entries WHERE id=?', [id]).single;
  ResearchModule moduleFor(Entry e) =>
      modules.firstWhere((m) => m.categories.any((c) => c.id == e.category));
  String categoryName(Entry e) =>
      moduleFor(e).categories.firstWhere((c) => c.id == e.category).title;
  List<Entry> forModule(
    ResearchModule m, {
    String? category,
    bool chronology = false,
  }) {
    final ordered = chronology
        ? """(SELECT MIN(CAST(json_extract(x.fields,'\$."Sort year"') AS INTEGER)) FROM entry_refs r JOIN entities x ON r.entity=x.id WHERE r.entry=e.id) ASC NULLS LAST,"""
        : '';
    return entries(
      '''SELECT e.* FROM entries e WHERE e.id IN (
        SELECT a.id FROM entries a JOIN categories c ON c.id=a.category WHERE c.module=? ${category == null ? '' : 'AND c.id=?'}
        UNION SELECT a.entry FROM entry_categories a JOIN categories c ON c.id=a.category WHERE c.module=? ${category == null ? '' : 'AND c.id=?'}
        ) ORDER BY $ordered
        CASE WHEN e.id IN ('nt.001','nt.002','nt.003','nt.004') THEN 0
        WHEN e.id='study.genealogy' THEN 1 WHEN e.kind='Directory profile' THEN 2 ELSE 3 END,
        CASE WHEN e.id LIKE 'nt.%' OR e.id LIKE 'hebrew.%' OR e.id LIKE 'prophecy.%' THEN e.id ELSE e.title END COLLATE NOCASE''',
      [m.id, ?category, m.id, ?category],
    );
  }

  Set<String> get populated => db
      .select(
        'SELECT category FROM entries UNION SELECT category FROM entry_categories',
      )
      .map((r) => r['category'] as String)
      .toSet();

  // Keep selected scripture chapters separate from excerpt-only PDF witnesses.
  List<ResearchEntity>? _verses;
  List<ResearchEntity> get verses => _verses ??= db
      .select(
        "SELECT p.* FROM entities p JOIN entities_related l ON p.id=l.origin WHERE l.role='Text edition' AND p.kind='passage' ORDER BY p.title",
      )
      .map(ResearchEntity.new)
      .toList();

  List<ResearchEntity> chapter(ResearchEntity passage) =>
      verses
          .where(
            (v) =>
                v.fields['Book'] == passage.fields['Book'] &&
                v.fields['Chapter'] == passage.fields['Chapter'] &&
                v.fields['Edition'] == passage.fields['Edition'],
          )
          .toList()
        ..sort(
          (a, b) =>
              int.parse(a.fields['Verse']!)
                  .compareTo(int.parse(b.fields['Verse']!)),
        );

  final _rank = <String, List<String>>{};
  List<Entry> search(String text, {bool debate = false}) {
    final terms = termsFor(text);
    if (terms.isEmpty) return entries('SELECT * FROM entries ORDER BY title');
    // A verse number must match as a whole token, even on prefix-only builds.
    bool number(String term) => int.tryParse(term) != null;
    final match = fts
        ? 'search_fts MATCH ?'
        : terms.map((t) => "instr(' ' || s.body || ' ',?)>0").join(' AND ');
    final args = fts
        ? [terms.map((t) => number(t) ? '"$t"' : '"$t"*').join(' AND ')]
        : [for (final t in terms) ' $t${number(t) ? ' ' : ''}'];
    final rows = entries(
      "SELECT e.* FROM ${fts ? 'search_fts' : 'search_documents'} s JOIN entries e ON e.id=s.entry WHERE $match ORDER BY ${fts ? 'rank,' : ''}e.title",
      args,
    );
    if (_rank.isEmpty) {
      for (final r in db.select(
        "SELECT entry,tag AS label FROM entry_tags UNION ALL SELECT r.entry,x.title FROM entry_refs r JOIN entities x ON x.id=r.entity WHERE x.kind IN ('word','passage','individual')",
      )) {
        (_rank[r['entry']] ??= []).add(normalize(r['label']));
      }
    }
    final phrase = normalize(text), compact = terms.join(' ');
    int score(Entry e) {
      if (document(e.id) != null) return -100;
      final headline = normalize(e.title);
      final labels = _rank[e.id] ?? [];
      final exact = labels.contains(phrase) || labels.contains(compact);
      final coverage = terms
          .where((t) => headline.split(' ').contains(t))
          .length;
      return (headline == phrase
              ? 160
              : headline.contains(phrase)
              ? 95
              : 0) +
          (exact ? 70 : 0) +
          30 * coverage ~/ terms.length +
          (e.fields.containsKey('Quick response') ? 5 : 0);
    }

    final order = {for (var i = 0; i < rows.length; i++) rows[i].id: i};
    final scores = {for (final e in rows) e.id: score(e)};
    rows.sort((a, b) {
      final diff = scores[b.id]! - scores[a.id]!;
      return diff != 0 ? diff : order[a.id]!.compareTo(order[b.id]!);
    });
    return rows;
  }

  ResearchEntity entity(String id) => ResearchEntity(
    db.select('SELECT * FROM entities WHERE id=?', [id]).single,
  );
  List<Json> linksFrom(String id) => db.select(
    'SELECT x.*,r.role FROM entities_related r JOIN entities x ON x.id=r.target WHERE r.origin=? ORDER BY x.title',
    [id],
  );
  List<Entry> referringEntries(String id) => entries(
    'SELECT DISTINCT e.* FROM entries e JOIN entry_refs r ON e.id=r.entry WHERE r.entity=? ORDER BY e.title',
    [id],
  );
  List<(Json, String)>? _entityText;
  List<Json> searchEntities(String query) {
    if (query.isEmpty) return [];
    final index = _entityText ??= [
      for (final r in db.select(
        'SELECT id,title,kind,source,fields FROM entities ORDER BY title',
      ))
        (
          r,
          normalize(
            [r['title'], ...(jsonDecode(r['fields']) as Map).values].join(' '),
          ),
        ),
    ];
    final needle = RegExp(
      '(?:^| )${RegExp.escape(query)}${RegExp(r'\d$').hasMatch(query) ? r'(?!\d)' : ''}',
    );
    return [
      for (final r in index)
        if (needle.hasMatch(r.$2)) r.$1,
    ];
  }

  String? periodFor(String id) {
    for (final r in refs(id)) {
      final entity = ResearchEntity(r);
      final period = entity.fields['Directory period'] ?? entity.fields['Date'];
      if (period != null) return period;
    }
    return null;
  }

  List<Json> refs(String entry) => db.select(
    'SELECT x.*,r.role FROM entry_refs r JOIN entities x ON x.id=r.entity WHERE r.entry=? ORDER BY x.kind,x.title',
    [entry],
  );
  List<Entry> related(String entry) => entries(
    'SELECT e.* FROM related_entries r JOIN entries e ON e.id=r.target WHERE r.origin=? ORDER BY e.title',
    [entry],
  );
  List<Json> tags(String entry) => db.select(
    'SELECT tag FROM entry_tags WHERE entry=? ORDER BY tag',
    [entry],
  );
  List<Json> get translations => db.select(
    "SELECT * FROM entities WHERE kind='translation' ORDER BY title",
  );
  List<Json> readerPassages(String edition) => db.select(
    """SELECT x.* FROM entities x JOIN entities_related r ON x.id=r.origin WHERE x.kind='passage' AND r.target=? AND r.role='Text edition' ORDER BY json_extract(x.fields,'\$.Book'), CAST(json_extract(x.fields,'\$.Chapter') AS INTEGER), CAST(json_extract(x.fields,'\$.Verse') AS INTEGER)""",
    [edition],
  );
  List<Json> get sources => db.select('SELECT * FROM sources ORDER BY title');
  Json source(String id) =>
      db.select('SELECT * FROM sources WHERE id=?', [id]).single;
  String pref(String key, String fallback) =>
      db.select('SELECT value FROM settings WHERE id=?', [
        key,
      ]).firstOrNull?['value'] ??
      fallback;
  void setPref(String key, String value) {
    db.execute(
      'INSERT INTO settings VALUES (?,?) ON CONFLICT(id) DO UPDATE SET value=excluded.value',
      [key, value],
    );
    notifyListeners();
  }

  String _flag(bool favorite) => favorite ? 'favorites' : 'bookmarks';
  bool marked(String id, {bool favorite = false}) => db.select(
    'SELECT 1 FROM ${_flag(favorite)} WHERE entry=?',
    [id],
  ).isNotEmpty;
  void toggle(String id, {bool favorite = false}) {
    final table = _flag(favorite);
    transaction(db, () {
      if (marked(id, favorite: favorite)) {
        db.execute('DELETE FROM $table WHERE entry=?', [id]);
      } else {
        db.execute('INSERT INTO $table VALUES (?)', [id]);
      }
    });
    notifyListeners();
  }

  List<Entry> markedEntries({bool favorite = false}) => entries(
    'SELECT e.* FROM entries e JOIN ${_flag(favorite)} b ON b.entry=e.id ORDER BY e.title',
  );
  String note(String id) =>
      db.select('SELECT body FROM notes WHERE entry=?', [
        id,
      ]).firstOrNull?['body'] ??
      '';
  void setNote(String id, String body) {
    if (body.trim().isEmpty) {
      db.execute('DELETE FROM notes WHERE entry=?', [id]);
    } else {
      db.execute(
        'INSERT INTO notes VALUES (?,?) ON CONFLICT(entry) DO UPDATE SET body=excluded.body',
        [id, body.trim()],
      );
    }
    notifyListeners();
  }

  List<Entry> get annotated => entries(
    'SELECT e.* FROM entries e JOIN notes n ON n.entry=e.id ORDER BY e.title',
  );
  void visit(String id) {
    db.execute('INSERT INTO history(entry,viewed) VALUES (?,?)', [
      id,
      DateTime.now().toUtc().toIso8601String(),
    ]);
    notifyListeners();
  }

  List<Entry> get recent => entries(
    'SELECT e.* FROM entries e JOIN history h ON h.entry=e.id GROUP BY e.id ORDER BY MAX(h.id) DESC LIMIT 12',
  );
  List<Json> get history => db.select(
    'SELECT h.*,e.title FROM history h JOIN entries e ON e.id=h.entry ORDER BY h.id DESC',
  );
  List<Json> get collections => db.select(
    'SELECT c.*,COUNT(i.entry) AS count FROM collections c LEFT JOIN collection_items i ON c.id=i.collection GROUP BY c.id ORDER BY c.name',
  );
  int createCollection(String name) {
    final value = name.trim();
    if (value.isEmpty) throw const FormatException('Enter a collection name.');
    db.execute('INSERT OR IGNORE INTO collections(name) VALUES (?)', [value]);
    notifyListeners();
    return db.select('SELECT id FROM collections WHERE name=?', [
      value,
    ]).single['id'];
  }

  List<Entry> inCollection(int id) => entries(
    'SELECT e.* FROM entries e JOIN collection_items i ON i.entry=e.id WHERE i.collection=? ORDER BY e.title',
    [id],
  );
  void collect(int id, String entry, bool include) {
    db.execute(
      include
          ? 'INSERT OR IGNORE INTO collection_items VALUES (?,?)'
          : 'DELETE FROM collection_items WHERE collection=? AND entry=?',
      [id, entry],
    );
    notifyListeners();
  }

  int get bytes =>
      (db.select('PRAGMA page_count').single.values.first as int) *
      (db.select('PRAGMA page_size').single.values.first as int);
}
