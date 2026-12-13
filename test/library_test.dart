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
    'the six PDF records, page assets and cross-references resolve',
    () async {
      expect(lib.documents, hasLength(6));
      expect(
        lib.forModule(lib.modules[13]).where((e) => lib.document(e.id) != null),
        hasLength(6),
      );
      final ids = {
        for (final m in lib.modules) ...[
          m.id,
          ...m.categories.map((c) => c.id),
        ],
      };
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      final assets = manifest.listAssets().toSet();
      var total = 0;
      for (final doc in lib.documents) {
        final record = lib.entry(doc.entryId);
        expect(lib.source(record.source)['status'], 'Permission documented');
        expect(record.status, 'Under review');
        expect(assets.contains(doc.asset), isTrue);
        expect(ids.containsAll(doc.locations), isTrue);
        for (var page = 1; page <= doc.count; page++) {
          expect(assets.contains(doc.image(page)), isTrue);
          expect(doc.heading(page), isNotEmpty);
          total++;
        }
        for (final id in doc.links.keys) {
          expect(lib.entry(id).id, id);
        }
      }
      expect(total, 198);
      expect(lib.document('document.nt')!.sections, hasLength(100));
      final hebrew = lib.document('document.hebrew')!;
      final prophecy = lib.document('document.prophecy')!;
      expect(hebrew.sections, hasLength(51));
      expect(prophecy.sections, hasLength(58));
      expect(hebrew.findPages('הָעַלְמָה'), contains(1));
      expect(prophecy.findPages('Isa 7:14'), [1]);
      expect(prophecy.appearsIn('m03', 'm03.c1'), isFalse);
      expect(prophecy.appearsIn('m03', 'm03.c2'), isTrue);
      expect(
        lib.document('document.nt')!.findPages('Matthew 1:1'),
        isNot(contains(1)),
      );
      expect(
        lib.document('document.mythicism')!.findPages('stylometry'),
        contains(73),
      );
      expect(lib.entry('document.mythicism').evidence, 'Hypothesis');
      final timeline = lib.forModule(lib.modules[7], chronology: true);
      expect(timeline.first.id, 'council.jerusalem');
      expect(timeline.last.id, 'council.vatican-ii');
      expect(timeline.where((e) => e.category == 'm08.c1'), hasLength(21));
      expect(lib.related('council.nicaea-i'), hasLength(2));
    },
  );
  test('upgrading the original catalog keeps bookmarks and notes', () {
    final previous = jsonDecode(
      File('test/fixtures/starter_v2.json').readAsStringSync(),
    );
    final p = previous['packages'][0];
    p['version'] = 1;
    p['entries'].removeWhere((e) => e['kind'] == 'Research');
    final old = Library(sqlite3.openInMemory(), lib.modules);
    addTearDown(old.db.close);
    old.importJson(jsonEncode(previous));
    old.toggle('study.isaiah');
    old.setNote('study.isaiah', 'Check both editions');
    expect(old.importJson(seed), 1);
    expect(old.marked('study.isaiah'), isTrue);
    expect(old.note('study.isaiah'), 'Check both editions');
    expect(old.importJson(seed), 0);
  });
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
  test('all modules, profiles, editions and native entries initialize', () {
    expect(lib.modules, hasLength(15));
    expect(lib.translations, hasLength(10));
    expect(lib.forModule(lib.modules[4]), hasLength(13));
    expect(
      lib.forModule(lib.modules[5]).where((e) => e.kind == 'Directory profile'),
      hasLength(11),
    );
    expect(lib.search('').where((e) => e.kind == 'Demonstration'), isEmpty);
    expect(lib.db.select('PRAGMA foreign_key_check'), isEmpty);
    expect(
      lib.forModule(lib.modules[4], chronology: true).first.title,
      'Clement of Rome',
    );
  });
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
          expect(l.search(query).map((e) => e.id), contains('hebrew.004'));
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
    p['version']++;
    expect(lib.importJson(jsonEncode(bundle)), 1);
    expect(lib.note('study.isaiah'), 'Keep note');
    expect(lib.search('Revised heading').single.title, 'Revised heading');
    final existing = lib.exportJson();
    p['version']++;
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
    p['version']++;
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
    expect(db.userVersion, 3);
    expect(db.select('SELECT value FROM settings').single['value'], 'Dark');
    db.userVersion = 99;
    expect(() => migrate(db), throwsStateError);
    expect(db.userVersion, 99);
  });

  test('the released v2 catalog and schema upgrade in place', () async {
    final db = sqlite3.openInMemory();
    addTearDown(db.close);
    final previous = Library(db, lib.modules);
    previous.importJson(
      File('test/fixtures/starter_v2.json').readAsStringSync(),
    );
    const id = 'study.genealogy';
    previous.toggle(id);
    previous.toggle(id, favorite: true);
    previous.setNote(id, 'A private note');
    previous.visit(id);
    final cid = previous.createCollection('Study');
    previous.collect(cid, id, true);
    previous.setPref('page.nt', '12');
    previous.setPref('scale', '1.3');
    previous.setPref('tab', '2');
    previous.setPref('theme', 'Dark');
    final before = previous.search('').map((e) => e.id).toSet();
    // Recreate exactly the v2 schema after loading its unmodified package.
    db.execute('DROP TABLE entry_categories');
    db.userVersion = 2;
    final upgraded = await Library.load(db);
    expect(db.userVersion, schemaVersion);
    expect(upgraded.search('').map((e) => e.id), containsAll(before));
    expect(upgraded.entry(id).kind, 'Research');
    expect(upgraded.marked(id), isTrue);
    expect(upgraded.marked(id, favorite: true), isTrue);
    expect(upgraded.note(id), 'A private note');
    expect(upgraded.recent.single.id, id);
    expect(upgraded.inCollection(cid).single.id, id);
    for (final pair in {
      'page.nt': '12',
      'scale': '1.3',
      'tab': '2',
      'theme': 'Dark',
    }.entries) {
      expect(upgraded.pref(pair.key, ''), pair.value);
    }
    expect(upgraded.importJson(seed), 0);
    expect(db.select('PRAGMA foreign_key_check'), isEmpty);
  });
  test('every supplied comparison resolves two quoted panels to its exact guide page', () {
    for (final k in ['nt', 'hebrew', 'prophecy']) {
      final doc = lib.document('document.$k')!;
      for (final (i, section) in doc.sections.indexed) {
        final id = '$k.${(i + 1).toString().padLeft(3, '0')}';
        expect(doc.links[id], section.page);
        final refs = lib
            .refs(id)
            .where((x) => jsonDecode(x['fields'])['Panel'] != null);
        expect(refs.length, 2);
        for (final r in refs) {
          final f = jsonDecode(r['fields']);
          expect(section.title, contains(r['title']));
          expect(f['English translation'], isNotEmpty);
          if (f['Focus'] != null) {
            expect(
              (f['English translation'] as String).toLowerCase(),
              contains((f['Focus'] as String).toLowerCase()),
            );
          }
        }
      }
    }
    expect(
      lib.refs('study.genealogy').where((r) => r['kind'] == 'lineage'),
      hasLength(6),
    );
    expect(lib.verses, hasLength(239));
    for (final m in lib.modules.take(11)) {
      for (final cat in m.categories) {
        expect(lib.forModule(m, category: cat.id), isNotEmpty, reason: cat.id);
      }
    }
  });
  test('native results lead for natural questions, spellings and abbreviated references', () {
    final fallback = Library(
      sqlite3.openInMemory(),
      lib.modules,
      enableFts: false,
    );
    addTearDown(fallback.db.close);
    fallback.importJson(seed);
    for (final index in [lib, fallback]) {
      for (final pair in {
        "Who was Joseph's father?": 'nt.001',
        'Genealogies of Jesus': 'study.genealogy',
        'Matthew 1:16': 'nt.001',
        'Mt.1:16': 'nt.001',
        'Luke 3:23': 'nt.001',
        'Lk 3:23': 'nt.001',
        'Isaiah 7:14': 'study.isaiah',
        'Almah': 'hebrew.001',
        'עַלְמָה': 'study.isaiah',
        'Virgin birth': 'prophecy.001',
        'Tacitus': 'profile.tacitus',
        'Chrestians': 'topic.chrestians',
        'Council of Nicea': 'council.nicaea-i',
        'Messiah requirements': 'expectation.1',
        'Death of Judas': 'nt.050',
      }.entries) {
        final hits = index.search(pair.key);
        expect(hits, isNotEmpty, reason: pair.key);
        if (pair.key == 'Virgin birth') {
          expect(
            hits.take(3).map((e) => e.id),
            containsAll(['study.isaiah', 'prophecy.001']),
          );
        } else {
          expect(hits.first.id, pair.value, reason: pair.key);
        }
      }
    }
  });
}
