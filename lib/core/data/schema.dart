import 'package:sqlite3/common.dart';

const schemaVersion = 3;

void transaction(CommonDatabase db, void Function() body) {
  db.execute('BEGIN IMMEDIATE');
  try {
    body();
    db.execute('COMMIT');
  } catch (_) {
    db.execute('ROLLBACK');
    rethrow;
  }
}

void migrate(CommonDatabase db) {
  db.execute('PRAGMA foreign_keys = ON');
  db.execute('PRAGMA busy_timeout = 5000');
  transaction(db, () {
    final version = db.userVersion;
    if (version > schemaVersion) {
      throw StateError('A newer app is required for this library.');
    }
    if (version < 1) db.execute(baseSchema);
    if (version < 2) db.execute(searchSchema);
    if (version < 3) db.execute(crossListingSchema);
    db.userVersion = schemaVersion;
  });
}

const crossListingSchema = '''
CREATE TABLE entry_categories (
  entry TEXT REFERENCES entries(id),
  category TEXT REFERENCES categories(id),
  PRIMARY KEY(entry, category)
);
CREATE INDEX category_entries ON entry_categories(category, entry);
''';

const baseSchema = '''
CREATE TABLE modules (id TEXT PRIMARY KEY, title TEXT NOT NULL);
CREATE TABLE categories (id TEXT PRIMARY KEY, module TEXT NOT NULL REFERENCES modules(id), title TEXT NOT NULL);
CREATE TABLE content_versions (id TEXT PRIMARY KEY, version INTEGER NOT NULL, package TEXT NOT NULL);
CREATE TABLE sources (id TEXT PRIMARY KEY, owner TEXT NOT NULL REFERENCES content_versions(id), title TEXT NOT NULL, attribution TEXT NOT NULL, license TEXT NOT NULL, status TEXT NOT NULL, verification TEXT NOT NULL, url TEXT);
CREATE TABLE entities (id TEXT PRIMARY KEY, owner TEXT NOT NULL REFERENCES content_versions(id), kind TEXT NOT NULL, title TEXT NOT NULL, source TEXT NOT NULL REFERENCES sources(id), fields TEXT NOT NULL);
CREATE TABLE entities_related (origin TEXT REFERENCES entities(id), target TEXT REFERENCES entities(id), role TEXT NOT NULL, PRIMARY KEY(origin,target,role));
CREATE TABLE entries (id TEXT PRIMARY KEY, owner TEXT NOT NULL REFERENCES content_versions(id), category TEXT NOT NULL REFERENCES categories(id), title TEXT NOT NULL, summary TEXT NOT NULL, kind TEXT NOT NULL, source TEXT NOT NULL REFERENCES sources(id), evidence TEXT NOT NULL, status TEXT NOT NULL, updated TEXT NOT NULL, fields TEXT NOT NULL);
CREATE TABLE entry_refs (entry TEXT REFERENCES entries(id), entity TEXT REFERENCES entities(id), role TEXT NOT NULL, PRIMARY KEY(entry,entity,role));
CREATE INDEX refs_by_entity ON entry_refs(entity);
CREATE TABLE tags (id TEXT PRIMARY KEY);
CREATE TABLE entry_tags (entry TEXT REFERENCES entries(id), tag TEXT REFERENCES tags(id), PRIMARY KEY(entry,tag));
CREATE TABLE related_entries (origin TEXT REFERENCES entries(id), target TEXT REFERENCES entries(id), PRIMARY KEY(origin,target));
CREATE TABLE bookmarks (entry TEXT PRIMARY KEY REFERENCES entries(id));
CREATE TABLE favorites (entry TEXT PRIMARY KEY REFERENCES entries(id));
CREATE TABLE notes (entry TEXT PRIMARY KEY REFERENCES entries(id), body TEXT NOT NULL);
CREATE TABLE collections (id INTEGER PRIMARY KEY, name TEXT NOT NULL UNIQUE);
CREATE TABLE collection_items (collection INTEGER REFERENCES collections(id), entry TEXT REFERENCES entries(id), PRIMARY KEY(collection,entry));
CREATE TABLE history (id INTEGER PRIMARY KEY, entry TEXT NOT NULL REFERENCES entries(id), viewed TEXT NOT NULL);
CREATE INDEX history_by_entry ON history(entry,id);
CREATE TABLE settings (id TEXT PRIMARY KEY, value TEXT NOT NULL);
''';

const searchSchema = '''
CREATE TABLE search_documents (entry TEXT PRIMARY KEY REFERENCES entries(id), body TEXT NOT NULL);
CREATE INDEX entries_by_category ON entries(category);
''';
