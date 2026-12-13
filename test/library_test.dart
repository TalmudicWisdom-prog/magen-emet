import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:magen_emet/core/data/library.dart';
import 'package:magen_emet/core/data/schema.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Library lib;
  late String seed;
  setUp(() async {
    lib = await Library.load(sqlite3.openInMemory());
    seed = await rootBundle.loadString('assets/content/starter.json');
  });
  tearDown(() => lib.db.close());
  test(
    'the documented independent package imports and links to the starter',
    () {
      final guide = File('docs/CONTENT_IMPORT.md').readAsStringSync();
      final sample = guide.split('```json').last.split('```').first;
      expect(lib.importJson(sample), 1);
      expect(lib.related('example.entry').single.id, 'study.emet');
      expect(
        lib.search('lexical study').map((e) => e.id),
        contains('example.entry'),
      );
      expect(lib.importJson(sample), 0);
    },
  );
  test(
    'all modules, profiles, editions and illustrative entries initialize',
    () {
      expect(lib.modules, hasLength(15));
      expect(lib.translations, hasLength(6));
      expect(lib.forModule(lib.modules[4]), hasLength(13));
      expect(
        lib
            .forModule(lib.modules[5])
            .where((e) => e.kind == 'Directory profile'),
        hasLength(11),
      );
      expect(
        lib.search('').where((e) => e.kind == 'Demonstration'),
        hasLength(4),
      );
      expect(lib.db.select('PRAGMA foreign_key_check'), isEmpty);
      expect(
        lib.forModule(lib.modules[4], chronology: true).first.title,
        'Clement of Rome',
      );
    },
  );
  test('Unicode and reference lookup match on FTS and on the fallback', () {
    expect(lib.fts, isTrue);
    final other = Library(
      sqlite3.openInMemory(),
      lib.modules,
      enableFts: false,
    );
    addTearDown(other.db.close);
    other.importJson(seed);
    for (final l in [lib, other]) {
      for (final query in ['Isa 7:14', 'παρθενος', 'עלמה', 'מְשִׁיחַ']) {
        if (query == 'מְשִׁיחַ') {
          expect(l.search(query), isEmpty);
        } else {
          expect(l.search(query).map((e) => e.id), contains('study.isaiah'));
        }
      }
      expect(l.search('אמת').map((e) => e.id), contains('study.emet'));
      expect(
        l.search('Flavius Josephus').map((e) => e.id),
        contains('study.josephus'),
      );
      expect(
        l.search('What does Isaiah 7:14 say?', debate: true).first.id,
        'study.isaiah',
      );
      expect(
        l.search('genealogical contradictions').map((e) => e.id),
        contains('study.genealogy'),
      );
      expect(l.search('") NOT-A-WITNESS-999 *'), isEmpty);
    }
  });
  test('personal state survives close and reopen of a real file', () async {
    final dir = await Directory.systemTemp.createTemp('magen-test');
    addTearDown(() => dir.delete(recursive: true));
    final path = '${dir.path}/test.db';
    final l = await Library.load(sqlite3.open(path));
    const id = 'study.isaiah';
    l.toggle(id);
    l.toggle(id, favorite: true);
    l.setNote(id, 'Compare editions.');
    l.visit(id);
    l.visit(id);
    final cid = l.createCollection('Reading');
    l.collect(cid, id, true);
    l.setPref('theme', 'Dark');
    l.db.close();
    final r = await Library.load(sqlite3.open(path));
    addTearDown(r.db.close);
    expect(r.marked(id), isTrue);
    expect(r.marked(id, favorite: true), isTrue);
    expect(r.note(id), 'Compare editions.');
    expect(r.history.length, 2);
    expect(r.recent.single.id, id);
    expect(r.inCollection(cid).single.id, id);
    expect(r.pref('theme', 'System'), 'Dark');
    expect(r.exportJson(), isNot(contains('Compare editions.')));
  });
  test('versioned imports upsert and reject conflicts, duplicates and missing references atomically', () {
    lib.setNote('study.isaiah', 'Keep note');
    expect(lib.importJson(seed), 0);
    final bundle = jsonDecode(seed),
        p = bundle['packages'][0],
        e = p['entries'][0];
    e['title'] = 'Revised heading';
    expect(() => lib.importJson(jsonEncode(bundle)), throwsFormatException);
    p['version'] = 2;
    expect(lib.importJson(jsonEncode(bundle)), 1);
    expect(lib.note('study.isaiah'), 'Keep note');
    expect(lib.search('Revised heading').single.title, 'Revised heading');
    final existing = lib.exportJson();
    p['version'] = 3;
    e['title'] = 'Rollback check';
    e['refs'].add({'entity': 'missing.id', 'role': 'Primary-source evidence'});
    expect(
      () => lib.importJson(jsonEncode(bundle)),
      throwsA(isA<SqliteException>()),
    );
    expect(lib.exportJson(), existing);
    e['refs'].removeLast();
    p['sources'].add(p['sources'][0]);
    expect(() => lib.importJson(jsonEncode(bundle)), throwsFormatException);
    expect(lib.search('Rollback check'), isEmpty);
    expect(() => lib.importJson(seed), throwsFormatException);
  });
  test('export round trip and linked reader text', () {
    final bundle = jsonDecode(seed), p = bundle['packages'][0];
    p['version'] = 2;
    p['entities'].add({
      'id': 'example.reader',
      'kind': 'passage',
      'title': 'Reader fixture',
      'source': 'src.project',
      'fields': {
        'Book': 'Test',
        'Chapter': '1',
        'Verse': '1',
        'English translation': 'Test fixture.',
      },
      'links': [
        {'target': 'edition.jps', 'role': 'Text edition'},
      ],
    });
    lib.importJson(jsonEncode(bundle));
    final next = Library(sqlite3.openInMemory(), lib.modules);
    addTearDown(next.db.close);
    next.importJson(lib.exportJson());
    expect(
      next.readerPassages('edition.jps').single['title'],
      'Reader fixture',
    );
    expect(next.exportJson(), lib.exportJson());
  });
  test('opening v1 upgrades schema, refuses future versions', () {
    final db = sqlite3.openInMemory();
    addTearDown(db.close);
    db.execute(baseSchema);
    db.userVersion = 1;
    db.execute("INSERT INTO settings VALUES ('theme','Dark')");
    migrate(db);
    expect(db.userVersion, 2);
    expect(db.select('SELECT value FROM settings').single['value'], 'Dark');
    db.userVersion = 99;
    expect(() => migrate(db), throwsStateError);
    expect(db.userVersion, 99);
  });
}
