import 'dart:convert';

import 'package:sqlite3/common.dart';

import 'models.dart';
import 'schema.dart';
import 'search_index.dart';

Never _bad(String message) => throw FormatException(message);
Json _object(dynamic value, String where) =>
    value is Json ? value : _bad('Expected an object at $where.');
List _list(Json obj, String key) =>
    obj[key] is List ? obj[key] : _bad('Expected an array for $key.');
String _str(Json obj, String key) =>
    obj[key] is String && (obj[key] as String).trim().isNotEmpty
    ? obj[key]
    : _bad('Missing text for $key.');
String _id(Json obj, String key) {
  final value = _str(obj, key);
  if (!RegExp(r'^[a-z][a-z0-9._-]{0,95}$').hasMatch(value)) {
    _bad('Invalid identifier: $value.');
  }
  return value;
}

void _keys(Json obj, List<String> allowed) {
  for (final key in obj.keys) {
    if (!allowed.contains(key)) _bad('Unknown field "$key".');
  }
}

String _option(Json obj, String key, List<String> choices) {
  final value = _str(obj, key);
  if (!choices.contains(value)) _bad('Unknown $key "$value".');
  return value;
}

Json _fields(Json obj, List<String> allowed) {
  final f = _object(obj['fields'], 'fields');
  _keys(f, allowed);
  for (final k in f.keys) {
    _str(f, k);
  }
  return f;
}

String? _url(dynamic value) {
  if (value == null) return null;
  final u = value is String ? Uri.tryParse(value) : null;
  if (u == null || !['https', 'http'].contains(u.scheme) || u.host.isEmpty) {
    _bad('Invalid source URL.');
  }
  return value;
}

dynamic _canonical(dynamic v) {
  if (v is Map) {
    return {
      for (final k in v.keys.cast<String>().toList()..sort())
        k: _canonical(v[k]),
    };
  }
  if (v is List) return v.map(_canonical).toList();
  return v;
}

class ContentImporter {
  ContentImporter(this.db, this.fts);
  final CommonDatabase db;
  final bool fts;

  int apply(String text) {
    final bundle = _object(jsonDecode(text), 'bundle');
    _keys(bundle, ['format', 'packages']);
    if (bundle['format'] != 1) _bad('Unsupported content format.');
    final packages = _list(bundle, 'packages');
    if (packages.isEmpty) _bad('The bundle has no packages.');
    var changed = 0;
    transaction(db, () {
      // Forward references may span packages within one import.
      db.execute('PRAGMA defer_foreign_keys = ON');
      final seen = <String>{};
      for (final raw in packages) {
        final p = _object(raw, 'package');
        final owner = _id(p, 'id');
        if (!seen.add(owner)) _bad('Duplicate package $owner.');
        _keys(p, ['id', 'version', 'sources', 'entities', 'entries']);
        final version = p['version'];
        if (version is! int || version < 1) {
          _bad('Expected a positive package version.');
        }
        final old = db.select('SELECT * FROM content_versions WHERE id=?', [
          owner,
        ]);
        final canonical = jsonEncode(_canonical(p));
        if (old.isNotEmpty) {
          final current = old.first;
          if (version < current['version']) {
            _bad('Package $owner is older than the installed version.');
          }
          if (version == current['version']) {
            if (canonical != current['package']) {
              _bad('Conflicting contents at version $version of $owner.');
            }
            continue;
          }
        }
        db.execute(
          'INSERT INTO content_versions VALUES (?,?,?) ON CONFLICT(id) DO UPDATE SET version=excluded.version,package=excluded.package',
          [owner, version, canonical],
        );
        for (final table in ['sources', 'entities', 'entries']) {
          final ids = <String>{};
          for (final raw in _list(p, table)) {
            final r = _object(raw, table);
            final id = _id(r, 'id');
            if (!ids.add(id)) _bad('Duplicate $table ID $id.');
            final existing = db.select('SELECT * FROM $table WHERE id=?', [id]);
            if (existing.isNotEmpty && existing.first['owner'] != owner) {
              _bad('$id belongs to another package.');
            }
            if (table == 'entities' &&
                existing.isNotEmpty &&
                existing.first['kind'] != r['kind']) {
              _bad('Cannot change entity type for $id.');
            }
            switch (table) {
              case 'sources':
                _source(r, owner);
              case 'entities':
                _entity(r, owner);
              case 'entries':
                _entry(r, owner);
            }
          }
          for (final row in db.select('SELECT id FROM $table WHERE owner=?', [
            owner,
          ])) {
            if (!ids.contains(row['id'])) {
              _bad('An update must retain existing ID ${row['id']}.');
            }
          }
        }
        changed++;
      }
      if (changed > 0) {
        final invalidEdition = db.select(
          "SELECT r.origin FROM entities_related r JOIN entities p ON p.id=r.origin JOIN entities t ON t.id=r.target WHERE r.role='Text edition' AND (p.kind!='passage' OR t.kind!='translation') LIMIT 1",
        );
        if (invalidEdition.isNotEmpty) {
          _bad('Text edition must link a passage to a translation.');
        }
        indexLibrary(db, fts);
      }
    });
    return changed;
  }

  void _put(String table, Json values) {
    final columns = values.keys.toList();
    db.execute(
      'INSERT INTO $table (${columns.join(',')}) VALUES (${List.filled(columns.length, '?').join(',')}) ON CONFLICT(id) DO UPDATE SET ${columns.skip(1).map((k) => '$k=excluded.$k').join(',')}',
      values.values.toList(),
    );
  }

  void _source(Json r, String owner) {
    _keys(r, [
      'id',
      'title',
      'attribution',
      'license',
      'status',
      'verification',
      'url',
    ]);
    _put('sources', {
      'id': r['id'],
      'owner': owner,
      'title': _str(r, 'title'),
      'attribution': _str(r, 'attribution'),
      'license': _str(r, 'license'),
      'status': _option(r, 'status', [
        'Pending',
        'Permission documented',
        'Public domain documented',
      ]),
      'verification': _option(r, 'verification', [
        'Pending verification',
        'Verified',
      ]),
      'url': _url(r['url']),
    });
  }

  void _entity(Json r, String owner) {
    _keys(r, ['id', 'kind', 'title', 'source', 'fields', 'links']);
    final kind = _option(r, 'kind', entityFields.keys.toList());
    final fields = _fields(r, entityFields[kind]!);
    if (fields.containsKey('Sort year') &&
        int.tryParse(fields['Sort year']) == null) {
      _bad('Sort year must be an integer.');
    }
    if (fields.containsKey('Classification')) {
      _option(fields, 'Classification', classifications);
    }
    if (fields.containsKey('URL')) _url(fields['URL']);
    _put('entities', {
      'id': r['id'],
      'owner': owner,
      'kind': kind,
      'title': _str(r, 'title'),
      'source': _id(r, 'source'),
      'fields': jsonEncode(fields),
    });
    db.execute('DELETE FROM entities_related WHERE origin=?', [r['id']]);
    for (final raw in _list(r, 'links')) {
      final link = _object(raw, 'entity link');
      _keys(link, ['target', 'role']);
      db.execute('INSERT INTO entities_related VALUES (?,?,?)', [
        r['id'],
        _id(link, 'target'),
        _str(link, 'role'),
      ]);
    }
  }

  void _entry(Json r, String owner) {
    _keys(r, [
      'id',
      'category',
      'title',
      'summary',
      'kind',
      'source',
      'evidence',
      'status',
      'updated',
      'fields',
      'refs',
      'tags',
      'related',
      'also',
    ]);
    final date = _str(r, 'updated');
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(date) ||
        DateTime.tryParse(date)?.toIso8601String().split('T').first != date) {
      _bad('Invalid update date.');
    }
    _put('entries', {
      'id': r['id'],
      'owner': owner,
      'category': _id(r, 'category'),
      'title': _str(r, 'title'),
      'summary': _str(r, 'summary'),
      'kind': _option(r, 'kind', [
        'Demonstration',
        'Directory profile',
        'Research',
      ]),
      'source': _id(r, 'source'),
      'evidence': _option(r, 'evidence', classifications),
      'status': _option(r, 'status', editorialStatuses),
      'updated': date,
      'fields': jsonEncode(_fields(r, entryFields)),
    });
    final id = r['id'];
    db.execute('DELETE FROM entry_categories WHERE entry=?', [id]);
    if (r.containsKey('also')) {
      for (final other in _list(r, 'also')) {
        if (other is! String || other == r['category']) {
          _bad('Invalid additional category.');
        }
        db.execute('INSERT INTO entry_categories VALUES (?,?)', [id, other]);
      }
    }
    db.execute('DELETE FROM entry_refs WHERE entry=?', [id]);
    db.execute('DELETE FROM entry_tags WHERE entry=?', [id]);
    db.execute('DELETE FROM related_entries WHERE origin=?', [id]);
    for (final raw in _list(r, 'refs')) {
      final ref = _object(raw, 'reference');
      _keys(ref, ['entity', 'role']);
      db.execute('INSERT INTO entry_refs VALUES (?,?,?)', [
        id,
        _id(ref, 'entity'),
        _option(ref, 'role', evidenceRoles),
      ]);
    }
    for (final t in _list(r, 'tags')) {
      if (t is! String || t.trim().isEmpty) _bad('Invalid tag.');
      db.execute('INSERT OR IGNORE INTO tags VALUES (?)', [t]);
      db.execute('INSERT INTO entry_tags VALUES (?,?)', [id, t]);
    }
    for (final target in _list(r, 'related')) {
      if (target is! String || target == id) _bad('Invalid related entry.');
      db.execute('INSERT INTO related_entries VALUES (?,?)', [id, target]);
    }
  }
}
