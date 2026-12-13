import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:sqlite3/common.dart';

import '../../app/scope.dart';
import '../../core/design/components.dart';
import '../../core/design/dialogs.dart';
import '../../core/design/theme.dart';
import '../research/entry_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.replay});
  final VoidCallback replay;
  @override
  Widget build(BuildContext c) {
    final lib = LibraryScope.of(c);
    Widget select(
      String title,
      String key,
      String fallback,
      Map<String, String> options,
    ) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        key: ValueKey('$key-${lib.pref(key, fallback)}'),
        initialValue: lib.pref(key, fallback),
        isExpanded: true,
        decoration: InputDecoration(labelText: title),
        items: [
          for (final pair in options.entries)
            DropdownMenuItem(
              value: pair.key,
              enabled: !pair.value.endsWith('(catalog only)'),
              child: Text(pair.value, overflow: TextOverflow.ellipsis),
            ),
        ],
        onChanged: (v) {
          if (v != null) lib.setPref(key, v);
        },
      ),
    );
    return PageBody(
      narrow: true,
      storageKey: 'settings',
      children: [
        const PageHeading('Settings', overline: 'WORKSPACE PREFERENCES'),
        ListTile(
          leading: const Icon(Icons.school_outlined),
          title: const Text('Replay tutorial'),
          onTap: replay,
        ),
        const SectionTitle('Appearance'),
        select('Theme', 'theme', 'System', {
          'System': 'System theme',
          'Light': 'Light theme',
          'Dark': 'Dark theme',
        }),
        select('Text size', 'scale', '1.0', readingSizes),
        const SectionTitle('Scripture reader'),
        select(
          'Default scripture translation',
          'translation',
          'edition.eng-web',
          {
            for (final t in lib.translations)
              t['id']: lib.readerPassages(t['id']).isEmpty
                  ? '${t['title']} (catalog only)'
                  : t['title'],
          },
        ),
        select('Original-language text', 'original', 'Show', {
          'Show': 'Show original-language text',
          'Hide': 'Hide original-language text',
        }),
        const SectionTitle('Local library'),
        Surface(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.storage_outlined),
                title: const Text('Offline storage'),
                subtitle: Text(
                  '${(lib.bytes / 1024).ceil()} KiB · ${lib.fts ? 'SQLite FTS5' : 'SQLite prefix search'} · schema ${lib.db.userVersion}',
                ),
              ),
              ListTile(
                leading: const Icon(Icons.import_export),
                title: const Text('Import and export'),
                subtitle: const Text('Versioned JSON research packages'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => openPage(c, const TransferScreen()),
              ),
              ListTile(
                leading: const Icon(Icons.library_books_outlined),
                title: const Text('Sources, Licenses & Attribution'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => openPage(c, const SourcesScreen()),
              ),
            ],
          ),
        ),
        const SectionTitle('Privacy'),
        const Surface(
          child: Text(
            'Research, bookmarks, reading history, and notes stay in the local database. The app has no accounts, analytics, advertising, or data collection. Research exports contain the editorial catalog only.',
          ),
        ),
        const SectionTitle('About Magen Emet'),
        const Surface(
          child: Text(
            'מגן אמת · Shield of Truth\nJewish Scriptural Defense & Historical Research\nVersion 0.2.0 (2) · Phase 2\nFree to use. Research assessments and editorial review are recorded separately.',
          ),
        ),
      ],
    );
  }
}

class TransferScreen extends StatefulWidget {
  const TransferScreen({super.key});
  @override
  State<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen> {
  String? message;
  bool busy = false;
  Future<void> run(Future<String?> Function() action) async {
    setState(() => busy = true);
    try {
      final result = await action();
      if (mounted && result != null) setState(() => message = result);
    } on FormatException catch (e) {
      if (mounted) setState(() => message = 'Import rejected. ${e.message}');
    } on SqliteException catch (e) {
      if (mounted) {
        setState(
          () => message =
              'Database rejected the package. Check its references and duplicate links. ${e.message}',
        );
      }
    } catch (e) {
      if (mounted) setState(() => message = 'File operation failed. $e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext c) {
    final lib = LibraryScope.of(c);
    String imported(String json) {
      final n = lib.importJson(json);
      return n == 0
          ? 'This package version is already installed.'
          : 'Imported $n content package(s).';
    }

    return PageBody(
      narrow: true,
      children: [
        const BackLink(),
        const PageHeading(
          'Import and export',
          description: 'Exchange research content as a local JSON file. Bookmarks, notes, and settings stay private.',
        ),
        const SectionTitle('Import research'),
        FilledButton.icon(
          onPressed: busy
              ? null
              : () => run(() async {
                  final file = await FilePicker.pickFile(
                    type: FileType.custom,
                    allowedExtensions: ['json'],
                  );
                  if (file == null) return null;
                  return imported(utf8.decode(await file.readAsBytes()));
                }),
          icon: const Icon(Icons.file_open_outlined),
          label: const Text('Choose JSON file'),
        ),
        TextButton(
          onPressed: busy
              ? null
              : () => run(() async {
                  final raw = await editText(
                    c,
                    'Research JSON',
                    lines: 6,
                    action: 'Import',
                  );
                  return raw == null ? null : imported(raw);
                }),
          child: const Text('Paste JSON instead'),
        ),
        const SectionTitle('Export research'),
        OutlinedButton.icon(
          onPressed: busy
              ? null
              : () => run(() async {
                  final uri = await FilePicker.saveFile(
                    fileName: 'magen-emet-research.json',
                    bytes: utf8.encode(lib.exportJson()),
                    mimeType: 'application/json',
                  );
                  return uri == null ? null : 'Research file exported.';
                }),
          icon: const Icon(Icons.save_alt),
          label: const Text('Save JSON file'),
        ),
        TextButton(
          onPressed: busy
              ? null
              : () => run(() async {
                  await Clipboard.setData(
                    ClipboardData(text: lib.exportJson()),
                  );
                  return 'Research JSON copied.';
                }),
          child: const Text('Copy research JSON'),
        ),
        if (message != null)
          Semantics(liveRegion: true, child: Surface(child: Text(message!))),
      ],
    );
  }
}

class SourcesScreen extends StatelessWidget {
  const SourcesScreen({super.key});
  @override
  Widget build(BuildContext c) {
    final lib = LibraryScope.of(c);
    return PageBody(
      narrow: true,
      children: [
        const BackLink(),
        const PageHeading(
          'Sources, Licenses & Attribution',
          description: 'Bundled and proposed resources, attribution and edition-specific verification. Permission to distribute a PDF does not establish the accuracy of its claims.',
        ),
        const SectionTitle('Project licensing'),
        const Text(
          'MIT is proposed for original application code. CC0 is proposed for eligible original research. Owner approval is pending. Third-party material retains its own terms.',
        ),
        const SectionTitle('Source registry'),
        for (final s in lib.sources)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Surface(
              padding: EdgeInsets.zero,
              child: ExpansionTile(
                title: Text(s['title']),
                subtitle: Text('Rights: ${s['status']} · ${s['verification']}'),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                expandedCrossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s['attribution']),
                  Text(s['license']),
                  if (s['url'] != null) ...[
                    SelectableText(s['url']),
                    TextButton(
                      onPressed: () => copyText(c, s['url'], 'Source URL'),
                      child: const Text('Copy source link'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        const SectionTitle('Software and fonts'),
        const Text(
          'Noto typefaces are licensed under the SIL Open Font License. SQLite is in the public domain. The sqlite3 Dart bindings and bundled WebAssembly runtime have individual notices.',
        ),
        TextButton(
          onPressed: () => showLicensePage(
            context: c,
            applicationName: 'Magen Emet',
            applicationVersion: '0.2.0',
          ),
          child: const Text('View license notices'),
        ),
      ],
    );
  }
}
