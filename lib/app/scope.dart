import 'package:material_ui/material_ui.dart';

import '../core/data/library.dart';

class LibraryScope extends InheritedNotifier<Library> {
  const LibraryScope({
    super.key,
    required Library library,
    required super.child,
  }) : super(notifier: library);
  static Library of(BuildContext c) =>
      c.dependOnInheritedWidgetOfExactType<LibraryScope>()!.notifier!;
}

void openPage(BuildContext context, Widget page) {
  FocusManager.instance.primaryFocus?.unfocus();
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
}
