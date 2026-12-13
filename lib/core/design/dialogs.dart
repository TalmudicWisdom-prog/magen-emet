import 'package:material_ui/material_ui.dart';

Future<String?> editText(
  BuildContext c,
  String title, {
  String initial = '',
  int lines = 1,
  String action = 'Save',
  String? hint,
}) => showDialog<String>(
  context: c,
  builder: (_) => _Editor(
    title: title,
    initial: initial,
    lines: lines,
    action: action,
    hint: hint,
  ),
);

class _Editor extends StatefulWidget {
  const _Editor({
    required this.title,
    required this.initial,
    required this.lines,
    required this.action,
    this.hint,
  });
  final String title, initial, action;
  final String? hint;
  final int lines;
  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  late final controller = TextEditingController(text: widget.initial);
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) => AlertDialog(
    scrollable: true,
    title: Text(widget.title),
    content: SizedBox(
      width: 500,
      child: TextField(
        controller: controller,
        autofocus: true,
        minLines: widget.lines,
        maxLines: widget.lines == 1 ? 1 : 12,
        decoration: InputDecoration(
          hintText: widget.hint,
          labelText: widget.title,
          alignLabelWithHint: true,
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(c),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(c, controller.text),
        child: Text(widget.action),
      ),
    ],
  );
}

void inform(BuildContext c, String text) => ScaffoldMessenger.of(c)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(text)));
