import 'package:web/web.dart' as web;

import '../data/documents.dart';

Future<void> openOriginal(
  LibraryDocument doc,
  int page, {
  bool download = false,
}) async {
  final uri = Uri.parse(web.document.baseURI)
      .resolve('assets/${doc.asset}${download ? '' : '#page=$page'}');
  final link = web.HTMLAnchorElement()
    ..href = uri.toString()
    ..target = '_blank'
    ..rel = 'noopener noreferrer';
  if (download) {
    link.download = doc.file;
    link.target = '_self';
  }
  link.click();
}
