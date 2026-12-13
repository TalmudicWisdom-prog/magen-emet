import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

Future<Database> openLibraryDatabase() async {
  final folder = await getApplicationSupportDirectory();
  await folder.create(recursive: true);
  return sqlite3.open('${folder.path}/magen-emet.sqlite');
}

// Native SQLite commits directly to the database file.
Future<void> flushLibrary() async {}
