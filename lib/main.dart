import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'app/app.dart';
import 'core/data/library.dart';
import 'core/platform/open_database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'Roboto',
    ], await rootBundle.loadString('assets/licenses/Roboto.txt'));
    yield LicenseEntryWithLineBreaks([
      'Noto fonts',
    ], await rootBundle.loadString('assets/licenses/Noto.txt'));
    yield LicenseEntryWithLineBreaks([
      'SQLite WebAssembly',
    ], await rootBundle.loadString('assets/licenses/SQLite.txt'));
  });
  await startLibrary();
}

Future<void> startLibrary() async {
  try {
    final db = await openLibraryDatabase();
    try {
      final library = await Library.load(db);
      await flushLibrary();
      runApp(MagenApp(library));
    } catch (_) {
      db.close();
      rethrow;
    }
  } catch (error) {
    runApp(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Unable to open the local library'),
                  SelectableText(error.toString()),
                  FilledButton(
                    onPressed: startLibrary,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
