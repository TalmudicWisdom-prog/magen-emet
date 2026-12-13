import 'package:sqlite3/wasm.dart';

IndexedDbFileSystem? _files;

Future<void> flushLibrary() async {
  // Automatic writes can have a running batch and another queued behind it.
  await _files?.flush();
  await _files?.flush();
}

Future<CommonDatabase> openLibraryDatabase() async {
  final engine = await WasmSqlite3.loadFromUrl(
    Uri.base.resolve('sqlite3.wasm'),
  );
  final files = await IndexedDbFileSystem.open(dbName: 'magen-emet');
  _files = files;
  engine.registerVirtualFileSystem(files, makeDefault: true);
  return engine.open('/library.sqlite');
}
