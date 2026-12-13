import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'theme.dart';
import '../../app/strings.dart';

class ShieldMark extends StatelessWidget {
  const ShieldMark({super.key, this.size = 42});
  final double size;
  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(painter: _Shield()),
  );
}

class _Shield extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 48);
    final shield = Path()
      ..moveTo(24, 1)
      ..lineTo(43, 7)
      ..lineTo(42, 26)
      ..quadraticBezierTo(40, 37, 24, 46)
      ..quadraticBezierTo(8, 37, 6, 26)
      ..lineTo(5, 7)
      ..close();
    canvas.drawPath(shield, Paint()..color = LibraryDesign.navy);
    canvas.save();
    canvas.translate(24, 23);
    canvas.scale(.89);
    canvas.translate(-24, -23);
    canvas.drawPath(
      shield,
      Paint()
        ..color = LibraryDesign.gold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    canvas.restore();
    final p = Paint()
      ..color = LibraryDesign.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeJoin = StrokeJoin.round;
    for (final angle in [-math.pi / 2, math.pi / 2]) {
      final path = Path();
      for (var j = 0; j < 3; j++) {
        final a = angle + j * math.pi * 2 / 3;
        final x = 24 + 10 * math.cos(a), y = 22 + 10 * math.sin(a);
        if (j == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(path..close(), p);
    }
  }

  @override
  bool shouldRepaint(_Shield oldDelegate) => false;
}

class PageBody extends StatelessWidget {
  const PageBody({
    super.key,
    required this.children,
    this.narrow = false,
    this.lazy = false,
    this.storageKey,
  });
  final List<Widget> children;
  final bool narrow;
  final bool lazy;
  final String? storageKey;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (c, b) {
      final inset = b.maxWidth >= 900
          ? 40.0
          : b.maxWidth >= 600
          ? 28.0
          : 16.0;
      return Material(
        color: Theme.of(c).scaffoldBackgroundColor,
        child: lazy
            ? ListView.builder(
                key: storageKey == null ? null : PageStorageKey(storageKey),
                padding: EdgeInsets.fromLTRB(inset, 12, inset, 40),
                itemCount: children.length,
                itemBuilder: (_, i) => Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: narrow ? 880 : LibraryDesign.maxWidth,
                    ),
                    child: SizedBox(width: double.infinity, child: children[i]),
                  ),
                ),
              )
            : ListView(
                key: storageKey == null ? null : PageStorageKey(storageKey),
                padding: EdgeInsets.fromLTRB(
                  inset,
                  b.maxWidth >= 600 ? 24 : 16,
                  inset,
                  40,
                ),
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: narrow ? 820 : LibraryDesign.maxWidth,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: children,
                      ),
                    ),
                  ),
                ],
              ),
      );
    },
  );
}

class Surface extends StatelessWidget {
  const Surface({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(18),
    this.color,
  });
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  final Color? color;
  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final content = Padding(padding: padding, child: child);
    return Material(
      color: color ?? s.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(LibraryDesign.radius),
        side: BorderSide(color: s.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? content
          : Semantics(
              container: true,
              button: true,
              onTap: onTap,
              child: InkWell(
                onTap: onTap,
                excludeFromSemantics: true,
                child: content,
              ),
            ),
    );
  }
}

class PageHeading extends StatelessWidget {
  const PageHeading(this.title, {super.key, this.description, this.overline});
  final String title;
  final String? description, overline;
  @override
  Widget build(BuildContext c) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (overline != null) ...[
          Text(overline!, style: label(c)),
          const SizedBox(height: 6),
        ],
        Semantics(header: true, child: Text(title, style: serif(c, 34))),
        if (description != null) ...[
          const SizedBox(height: 8),
          Text(
            description!,
            style: TextStyle(
              color: Theme.of(c).colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
        ],
      ],
    ),
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext c) => Padding(
    padding: const EdgeInsets.fromLTRB(0, 20, 0, 12),
    child: Semantics(header: true, child: Text(text, style: serif(c, 24))),
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState(
    this.title,
    this.detail, {
    super.key,
    this.icon = Icons.menu_book_outlined,
  });
  final String title, detail;
  final IconData icon;
  @override
  Widget build(BuildContext c) => Surface(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Theme.of(c).colorScheme.onSurfaceVariant),
        const SizedBox(height: 12),
        Text(title, style: serif(c, 21)),
        const SizedBox(height: 5),
        Text(detail),
      ],
    ),
  );
}

class BackLink extends StatelessWidget {
  const BackLink({super.key});
  @override
  Widget build(BuildContext c) => Align(
    alignment: Alignment.centerLeft,
    child: TextButton.icon(
      onPressed: () => Navigator.of(c).maybePop(),
      icon: const Icon(Icons.arrow_back, size: 18),
      label: Text(LibraryStrings.of(c).back),
    ),
  );
}

class SymbolTile extends StatelessWidget {
  const SymbolTile(this.icon, this.tone, {super.key, this.size = 40});
  final IconData icon;
  final Color tone;
  final double size;
  @override
  Widget build(BuildContext c) {
    final dark = Theme.of(c).brightness == Brightness.dark;
    final fg = dark ? Color.lerp(tone, Colors.white, .48)! : tone;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: fg.withValues(alpha: dark ? 0.13 : 0.10),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: fg, size: size * .53),
    );
  }
}
