import 'package:web/web.dart' as web;

import '../data/documents.dart';

Future<void> openOriginal(LibraryDocument doc, int page) async {
  final uri = Uri.parse(web.document.baseURI)
      .resolve('assets/${doc.asset}#page=$page');
  final link = web.HTMLAnchorElement()
    ..href = uri.toString()
    ..target = '_blank'
    ..rel = 'noopener noreferrer';
  link.click();
}
