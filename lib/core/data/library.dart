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
      'SELECT e.* FROM entries e JOIN categories c ON c.id=e.category WHERE c.module=? ${category == null ? '' : 'AND c.id=?'} ORDER BY ${ordered}e.title COLLATE NOCASE',
      [m.id, ?category],
    );
  }

  List<Entry> search(String text, {bool debate = false}) {
    final terms = termsFor(text);
    final condition = debate
        ? """ AND (json_extract(e.fields,'\$."Quick response"') IS NOT NULL OR json_extract(e.fields,'\$."Original claim"') IS NOT NULL OR EXISTS(SELECT 1 FROM entry_refs r JOIN entities x ON x.id=r.entity WHERE r.entry=e.id AND x.kind='claim'))"""
        : '';
    if (terms.isEmpty) {
      return entries(
        'SELECT e.* FROM entries e WHERE 1=1 $condition ORDER BY e.kind,e.title',
      );
    }
    if (fts) {
      final match = terms.map((t) => '"$t"*').join(debate ? ' OR ' : ' AND ');
      return entries(
        'SELECT e.* FROM search_fts s JOIN entries e ON e.id=s.entry WHERE search_fts MATCH ? $condition ORDER BY rank,e.title',
        [match],
      );
    }
    final keys = terms
        .map((t) => 'instr(\' \' || s.body,?)>0')
        .join(debate ? ' OR ' : ' AND ');
    return entries(
      'SELECT e.* FROM search_documents s JOIN entries e ON e.id=s.entry WHERE ($keys) $condition ORDER BY e.title',
      terms.map((t) => ' $t').toList(),
    );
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
  List<Json> searchEntities(String query) {
    if (query.isEmpty) return [];
    return db
        .select('SELECT id,title,kind,fields FROM entities ORDER BY title')
        .where((r) {
          final fields = jsonDecode(r['fields']) as Map;
          return normalize([r['title'], ...fields.values].join(' '))
              .contains(query);
        })
        .toList();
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
