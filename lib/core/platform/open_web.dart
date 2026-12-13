import 'package:sqlite3/wasm.dart';

Future<CommonDatabase> openLibraryDatabase() async {
  final engine = await WasmSqlite3.loadFromUrl(
    Uri.base.resolve('sqlite3.wasm'),
  );
  engine.registerVirtualFileSystem(
    await IndexedDbFileSystem.open(dbName: 'magen-emet'),
    makeDefault: true,
  );
  return engine.open('/library.sqlite');
}
