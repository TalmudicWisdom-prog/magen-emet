import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';

import '../data/documents.dart';

Future<void> openOriginal(
  LibraryDocument doc,
  int page, {
  bool download = false,
}) async {
  final data = await rootBundle.load(doc.asset);
  await FilePicker.saveFile(
    fileName: doc.file,
    mimeType: 'application/pdf',
    bytes: data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
  );
}
