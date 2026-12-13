import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:magen_emet/app/app.dart';
import 'package:magen_emet/core/data/library.dart';
import 'package:magen_emet/features/library/module_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Library lib;
  setUp(() async {
    lib = await Library.load(sqlite3.openInMemory());
    lib.setPref("tutorial", "skipped");
  });
  tearDown(() => lib.db.close());
  testWidgets('read a PDF, change pages, switch to text and resume', (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(MagenApp(lib));
    await t.pumpAndSettle();
    await t.tap(find.text('Search').last);
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Sources'));
    await t.pumpAndSettle();
    await t.tap(find.text('Sources'));
    await t.pumpAndSettle();
    await t.tap(find.text('Contradictions in the NT'));
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Read PDF'));
    await t.pumpAndSettle();
    await t.tap(find.text('Read PDF'));
    await t.pumpAndSettle();
    expect(find.text('Page 1 of 21'), findsOneWidget);
    await t.tap(find.byTooltip('Zoom in'));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Next page'));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Show extracted text'));
    await t.pumpAndSettle();
    expect(find.textContaining('Genesis 32:30'), findsOneWidget);
    await t.tap(find.byTooltip('Back'));
    await t.pumpAndSettle();
    expect(find.text('Resume on page 2'), findsOneWidget);
  });
  testWidgets(
    'debate displays the cited passages and keeps the selected text size',
    (t) async {
      await t.pumpWidget(MagenApp(lib));
      await t.pumpAndSettle();
      await t.tap(find.text('Debate').last);
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField), 'What does Isaiah 7:14 say?');
      await t.pumpAndSettle();
      expect(find.text('Isaiah 7:14'), findsWidgets);
      expect(find.text('Matthew 1:23'), findsWidgets);
      await t.tap(find.text('Academic response'));
      await t.pumpAndSettle();
      expect(find.textContaining('A typological reading allows'), findsWidgets);
      await t.tap(find.byTooltip('Increase text size'));
      await t.pumpAndSettle();
      expect(lib.pref('scale', '1.0'), '1.15');
    },
  );
  testWidgets('all 15 directory cards open and return to the same directory', (
    t,
  ) async {
    await t.pumpWidget(MagenApp(lib));
    await t.pumpAndSettle();
    for (final m in lib.modules) {
      final card = find.text(m.title).last;
      await t.ensureVisible(card);
      await t.pumpAndSettle();
      await t.tap(card);
      await t.pumpAndSettle();
      expect(find.byType(ModuleScreen), findsOneWidget);
      if (!['m12', 'm13', 'm15'].contains(m.id)) {
        expect(find.text(m.categories.first.title), findsWidgets);
      }
      await t.pageBackWithButton();
      await t.pumpAndSettle();
    }
  });
  testWidgets('tabs preserve search, entry navigation, notes and bookmarks', (
    t,
  ) async {
    await t.pumpWidget(MagenApp(lib));
    await t.pumpAndSettle();
    await t.tap(find.text('Search').last);
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'Isa 7:14');
    await t.pumpAndSettle();
    await t.tap(find.text('Reading Isaiah 7:14 in context'));
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Bookmark'));
    await t.pumpAndSettle();
    await t.tap(find.text('Bookmark'));
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Add note'));
    await t.pumpAndSettle();
    await t.tap(find.text('Add note'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'My local note');
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    await t.tap(find.text('Saved').last);
    await t.pumpAndSettle();
    expect(find.text('Reading Isaiah 7:14 in context'), findsOneWidget);
    await t.tap(find.text('Search').last);
    await t.pumpAndSettle();
    expect(find.text('My local note'), findsOneWidget);
    await t.pageBackWithButton();
    await t.pumpAndSettle();
    expect(find.text('Isa 7:14'), findsOneWidget);
  });
  testWidgets('guided tour walks real screens, persists, and replays', (
    t,
  ) async {
    lib.setPref('tutorial', '');
    await t.pumpWidget(MagenApp(lib));
    await t.pumpAndSettle();
    Future<void> tap(String label) async {
      await t.ensureVisible(find.text(label).first);
      await t.pumpAndSettle();
      await t.tap(find.text(label).first);
      await t.pumpAndSettle();
    }

    await tap('Next');
    await tap('Genealogical contradictions');
    expect(find.text('Matthew 1:16'), findsOneWidget);
    expect(find.text('Luke 3:23'), findsOneWidget);
    await tap('Next');
    expect(find.text('Joseph’s father — Jacob or Heli?'), findsOneWidget);
    await tap('Next');
    expect(find.text('Copy response'), findsWidgets);
    await tap('Next');
    await tap('Save example');
    expect(lib.marked('nt.001'), isTrue);
    await tap('Finish');
    expect(lib.pref('tutorial', ''), 'completed');
    await tap('Settings');
    await tap('Replay tutorial');
    await tap('Skip tutorial');
    expect(lib.pref('tutorial', ''), 'skipped');
  });
  testWidgets(
    'narrow layouts show stacked evidence at 150 percent and retain category',
    (t) async {
      t.view.physicalSize = const Size(375, 812);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      lib.setPref('theme', 'Dark');
      lib.setPref('scale', '1.5');
      await t.pumpWidget(MagenApp(lib));
      await t.pumpAndSettle();
      Future<void> tap(String text) async {
        final target = find.text(text).first;
        await t.ensureVisible(target);
        await t.pumpAndSettle();
        await t.tap(target);
        await t.pumpAndSettle();
      }

      await tap('New Testament Contradictions');
      await tap('Genealogical contradictions');
      expect(
        t.getTopLeft(find.text('Luke 3:23')).dy,
        greaterThan(t.getTopLeft(find.text('Matthew 1:16')).dy),
      );
      await tap('Study & notes');
      await t.pageBackWithButton();
      await t.pumpAndSettle();
      expect(find.text('Study & notes'), findsWidgets);
      final list = t.state<ScrollableState>(
        find
            .descendant(
              of: find.byType(ModuleScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(list.position.pixels, greaterThan(0));
      list.position.jumpTo(0);
      await t.pumpAndSettle();
      expect(find.text('All categories'), findsOneWidget);
      expect(lib.recent.first.id, 'nt.001');
      await tap('All categories');
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await tap('Translation and Linguistic Analysis');
      await tap('Biblical Hebrew');
      expect(find.text('העלמה'), findsWidgets);
    },
  );
  testWidgets('small screen, increased type and dark appearance', (t) async {
    t.view.physicalSize = const Size(375, 812);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    lib.setPref('theme', 'Dark');
    lib.setPref('scale', '1.5');
    await t.pumpWidget(MagenApp(lib));
    await t.pumpAndSettle();

    expect(
      Theme.of(t.element(find.text('Module directory'))).brightness,
      Brightness.dark,
    );
    await t.tap(find.text('Settings').last);
    await t.pumpAndSettle();
    expect(find.text('Dark theme'), findsOneWidget);
  });
}

extension on WidgetTester {
  Future<void> pageBackWithButton() async {
    final back = find.text('Back').first;
    await ensureVisible(back);
    await pumpAndSettle();
    await tap(back);
  }
}
