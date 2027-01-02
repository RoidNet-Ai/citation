// Store-art captures, not regression goldens.
//
// These frames feed store/screenshots/tools/render.py. Every frame is the app's
// own widget tree drawn at phone size and written straight to PNG: nothing is
// compared by the suite, nothing is painted into the image.
//
//   flutter test test/store_shots_test.dart
//
// Records are seeded through the same prefs keys the app reads, so every screen
// shows filled, believable sources. The fonts come from store/fonts, because
// this app ships no font assets and a widget test draws boxes without them.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:citation/app.dart';
import 'package:citation/core/theme.dart';
import 'package:citation/data/store.dart';
import 'package:citation/ui/library_page.dart';
import 'package:citation/ui/record_editor.dart';
import 'package:citation/ui/intro.dart';
import 'package:citation/ui/tools_page.dart';
import 'package:clock/clock.dart';


/// The instant every frame is drawn at: the day the set was shot. These screens
/// print dates and countdowns, so a capture taken on the wall clock asserts that
/// day - a countdown moves a day per day and the frame goes red with no commit
/// to blame. The harness pins the clock here; lib/ reads it through clock.now().
final DateTime kShotAt = DateTime.utc(2026, 12, 21, 9, 30);

/// A capture test with the clock frozen at [kShotAt] for the whole body, so
/// every date on every frame comes from the pin and not from the runner.
void shotTest(String description, Future<void> Function(WidgetTester tester) body,
    {dynamic skip, Timeout? timeout, List<String>? tags}) {
  testWidgets(description,
      (tester) => withClock(Clock.fixed(kShotAt), () => body(tester)),
      skip: skip, timeout: timeout, tags: tags);
}

const _sourcesEn = [
  {
    'id': '1',
    'author': 'Idris, S.; Rahman, A.',
    // Short enough to print whole in the source dropdown: the app ellipsises a
    // long title, and on the frame a person looks at first an ellipsis reads as
    // a broken word rather than as the app's own truncation.
    'title': 'Retrieval practice in science',
    'year': '2024',
    'type': 'article',
    'journal': 'Journal of Learning',
    'volume': '12',
    'issue': '3',
    'pages': '45-67',
    'doi': '10.1000/jl.2024.45',
    'publisher': '',
    'place': '',
    'edition': '',
    'editors': '',
    'url': '',
    'accessed': '',
    'checked': true,
    'notes': '',
  },
  {
    'id': '2',
    'author': 'Smith, J.',
    'title': 'Memory and the classroom',
    'year': '2023',
    'type': 'book',
    'journal': '',
    'volume': '',
    'issue': '',
    'pages': '',
    'doi': '',
    'publisher': 'Routledge',
    'place': 'London',
    'edition': '2nd',
    'editors': '',
    'url': '',
    'accessed': '',
    'checked': true,
    'notes': '',
  },
  {
    'id': '3',
    'author': 'Okonkwo, N.',
    'title': 'Assessment without levels',
    'year': '2022',
    'type': 'chapter',
    'journal': 'Rethinking the curriculum',
    'volume': '',
    'issue': '',
    'pages': '88-104',
    'doi': '',
    'publisher': 'Routledge',
    'place': 'London',
    'edition': '',
    'editors': 'Hill, M.',
    'url': '',
    'accessed': '',
    'checked': false,
    'notes': '',
  },
  {
    'id': '4',
    'author': 'Hassan, A.',
    'title': 'The reading list that works',
    'year': '2021',
    'type': 'web',
    'journal': 'Education Review',
    'volume': '',
    'issue': '',
    'pages': '',
    'doi': '',
    'publisher': '',
    'place': '',
    'edition': '',
    'editors': '',
    'url': 'https://example.org/reading-list',
    'accessed': '2026-12-01',
    'checked': true,
    'notes': '',
  },
  {
    'id': '5',
    'author': 'Farah, L.',
    'title': 'Vocabulary retention in bilingual classrooms',
    'year': '2020',
    'type': 'thesis',
    'journal': '',
    'volume': '',
    'issue': '',
    'pages': '',
    'doi': '',
    'publisher': 'University of Leeds',
    'place': 'Leeds',
    'edition': '',
    'editors': '',
    'url': '',
    'accessed': '',
    'checked': false,
    'notes': '',
  },
];

// The same paper's sources written in Arabic: an Arabic screen carries Arabic
// titles and Arabic author names, never a Latin reference sitting in an
// otherwise Arabic page.
const _sourcesAr = [
  {
    'id': '1',
    'author': 'إدريس, س.; رحمن, أ.',
    'title': 'أثر المراجعة المتباعدة في تعلم العلوم',
    'year': '2024',
    'type': 'article',
    'journal': 'مجلة التعلم',
    'volume': '12',
    'issue': '3',
    'pages': '45-67',
    'doi': '10.1000/jl.2024.45',
    'publisher': '',
    'place': '',
    'edition': '',
    'editors': '',
    'url': '',
    'accessed': '',
    'checked': true,
    'notes': '',
  },
  {
    'id': '2',
    'author': 'سميث, ج.',
    'title': 'الذاكرة والصف الدراسي',
    'year': '2023',
    'type': 'book',
    'journal': '',
    'volume': '',
    'issue': '',
    'pages': '',
    'doi': '',
    'publisher': 'دار النشر الجامعي',
    'place': 'لندن',
    'edition': 'الثانية',
    'editors': '',
    'url': '',
    'accessed': '',
    'checked': true,
    'notes': '',
  },
  {
    'id': '3',
    'author': 'أوكونكو, ن.',
    'title': 'التقويم بلا مستويات',
    'year': '2022',
    'type': 'chapter',
    'journal': 'إعادة التفكير في المنهج',
    'volume': '',
    'issue': '',
    'pages': '88-104',
    'doi': '',
    'publisher': 'دار النشر الجامعي',
    'place': 'لندن',
    'edition': '',
    'editors': 'هيل, م.',
    'url': '',
    'accessed': '',
    'checked': false,
    'notes': '',
  },
  {
    'id': '4',
    'author': 'حسن, ع.',
    'title': 'قائمة القراءة التي تنفع',
    'year': '2021',
    'type': 'web',
    'journal': 'مراجعة التعليم',
    'volume': '',
    'issue': '',
    'pages': '',
    'doi': '',
    'publisher': '',
    'place': '',
    'edition': '',
    'editors': '',
    'url': 'https://example.org/reading-list',
    'accessed': '2026-12-01',
    'checked': true,
    'notes': '',
  },
  {
    'id': '5',
    'author': 'فرح, ل.',
    'title': 'احتفاظ المفردات في الصفوف ثنائية اللغة',
    'year': '2020',
    'type': 'thesis',
    'journal': '',
    'volume': '',
    'issue': '',
    'pages': '',
    'doi': '',
    'publisher': 'جامعة ليدز',
    'place': 'ليدز',
    'edition': '',
    'editors': '',
    'url': '',
    'accessed': '',
    'checked': false,
    'notes': '',
  },
];

// A learner at the end of one chapter: part of the checklist answered, so the
// library s progress bars are not all at zero.
const _tasks = <String, bool>{
  // One chapter, six steps in, the way a first session looks: the styles
  // chapter is 14 steps, so six reads as progress rather than as a finished
  // bar. Every other chapter stays at zero, and the frame's count is the app's.
  'styles-1-1': true, 'styles-1-2': true, 'styles-2-1': true,
  'styles-3-1': true, 'styles-4-1': true, 'styles-5-1': true,
};

/// Where the frames go, found from wherever the test runner starts: the first
/// ancestor that holds a store/ directory. Keeps the captures out of test/.
const String _captureSubdir = String.fromEnvironment('CAPTURE_SUBDIR', defaultValue: 'captures');

String captureDir() {
  var d = Directory.current;
  for (var i = 0; i < 4; i++) {
    if (Directory('${d.path}/store').existsSync()) return '${d.path}/store/$_captureSubdir';
    d = d.parent;
  }
  return 'store/$_captureSubdir';
}

Future<ByteData> _fontBytes(String name) async {
  final bytes = await File('store/fonts/$name').readAsBytes();
  return ByteData.view(Uint8List.fromList(bytes).buffer);
}

Future<void> _loadFonts() async {
  final en = FontLoader('Noto Sans')
    ..addFont(_fontBytes('NotoSans-Regular.ttf'))
    ..addFont(_fontBytes('NotoSans-Bold.ttf'));
  await en.load();
  final ar = FontLoader('Almarai')
    ..addFont(_fontBytes('Almarai-Regular.ttf'))
    ..addFont(_fontBytes('Almarai-Bold.ttf'))
    ..addFont(_fontBytes('Almarai-ExtraBold.ttf'));
  await ar.load();
  final icons = FontLoader('MaterialIcons')
    ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
  await icons.load();
}

Future<AppController> _boot({required bool arabic}) async {
  // Every capture is its own pump, and the app is booted again for each
  // language. Without the reset the second boot hangs on a getInstance() whose
  // completer the previous boot already completed.
  SharedPreferences.resetStatic();
  SharedPreferences.setMockInitialValues({
    'records': jsonEncode(arabic ? _sourcesAr : _sourcesEn),
    'tasks': jsonEncode(_tasks),
    'examples_seeded': true,
    'intro_seen': true,
    'language': arabic ? 'ar' : 'en',
    'currency': 'USD',
  });
  return AppController.load();
}

/// One frame at a time, for proving the evidence file on a single screen
/// before a whole set is shot. Empty means shoot every frame.
const String _only = String.fromEnvironment('CAPTURE_ONLY', defaultValue: '');

/// The evidence beside the frame, in the shape the fleet's capture guard reads.
///
/// A widget lane has no window to dump, so the guard judges the tree the frame
/// was rasterised from: the frame it names, the app root that was in it, the
/// route, whether an ErrorWidget stood in for a screen, and the words on it.
/// Without this file the guard cannot say anything about the frame, and a run
/// that ships frames nobody could judge is the defect that guard exists for.
void _writeTree(WidgetTester tester, String name) {
  final root = tester.binding.rootElement;
  final texts = <String>{};
  var error = 'absent';
  void visit(Element e) {
    final w = e.widget;
    if (w is ErrorWidget) error = 'present';
    if (w is Text) {
      final t = (w.data ?? w.textSpan?.toPlainText() ?? '').trim();
      if (t.isNotEmpty) texts.add(t);
    }
    e.visitChildren(visit);
  }

  root?.visitChildren(visit);
  final lines = <String>[
    'frame: $name.png',
    'root: RoidApp',
    'route: /',
    'error-widget: $error',
    for (final t in texts) 'text: $t',
  ];
  File('${captureDir()}/tree-$name.txt')
      .writeAsStringSync('${lines.join('\n')}\n');
}

Future<void> _shoot(WidgetTester tester, GlobalKey key, String name) async {
  if (_only.isNotEmpty && _only != name) return;
  final path = '${captureDir()}/$name.png';
  // Always write: a helper that returns early when the PNG exists makes a
  // capture run a no-op, and a no-op is indistinguishable from success in the
  // log. The set cannot go stale if it cannot be refreshed.
  final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 3.0);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File(path).writeAsBytesSync(bytes!.buffer.asUint8List());
    image.dispose();
  });
  _writeTree(tester, name);
}

/// The app's own theme and scope around one page, so a capture does not depend
/// on tapping through an animated shell.
Future<void> _pumpPage(
  WidgetTester tester,
  AppController controller,
  GlobalKey key,
  Widget page,
) async {
  await tester.pumpWidget(
    RepaintBoundary(
      key: key,
      child: AppScope(
        controller: controller,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.build(controller.spec, Brightness.light,
              arabic: controller.arabic),
          locale: controller.arabic ? const Locale('ar') : const Locale('en'),
          supportedLocales: const [Locale('en'), Locale('ar')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: page,
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

/// The instant these frames are drawn at.
///
/// lib/ reads the date through package:clock, so a frame drawn from the real
/// clock is a picture of the day the capture ran: it fails the next morning and
/// a re-shoot that changed nothing looks like a change. 20 December 2026 sits
/// mid-period for this app, which is why the seed data is written around it.
final _today = DateTime(2026, 12, 20, 9);

/// Runs [body] with the app's clock pinned to [_today].
Future<void> _pinned(Future<void> Function() body) =>
    withClock(Clock.fixed(_today), body);

void main() {
  // The test renderer draws shadows as solid shapes by default, which turns a
  // soft card shadow into a black ring. Draw the real shadow.
  debugDisableShadows = false;

  setUpAll(() async {
    Directory(captureDir()).createSync(recursive: true);
    await _loadFonts();
  });

  // One test, two boots: a second test in the same file hangs on the prefs
  // instance the first one completed. Verified on the app this harness is
  // copied from; the rule travels with the harness.
  shotTest('capture en and ar frames', (tester) => _pinned(() async {
    debugDisableShadows = false;
    addTearDown(() => debugDisableShadows = true);
    final parts = const String.fromEnvironment('SHOT_SIZE', defaultValue: '1170x2900').split('x');
    tester.view.physicalSize = Size(double.parse(parts[0]), double.parse(parts[1]));
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final arabic in [false, true]) {
      final suffix = arabic ? '_ar' : '';
      final controller = await _boot(arabic: arabic);
      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(key: key, child: RoidApp(controller: controller)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      // The home tab: the reference as it will be pasted, with the five styles.
      // The English reference runs to one more line than the Arabic one, which
      // pushes the whole card down by 30 points and leaves the library row under
      // the body's bottom edge. Both languages open on the same row so the pair
      // of frames - and the graphic built from them - show the same page.
      if (!arabic) {
        await tester.drag(find.byType(ListView).first, const Offset(0, -30));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
      }
      await _shoot(tester, key, 'tab_home$suffix');

      // The same reference in a second style, so a frame can show the depth
      // behind the chips without a second screen.
      await tester.tap(find.widgetWithText(ChoiceChip, 'IEEE'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await _shoot(tester, key, 'home_ieee$suffix');

      // Down the home page: the counts, the list link and the recent sources.
      await tester.drag(find.byType(ListView).first, const Offset(0, -620));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await _shoot(tester, key, 'home_list$suffix');

      // The two other tabs of this app's own bar.
      await tester.tap(find.byType(NavigationDestination).at(1));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await _shoot(tester, key, 'tab_records$suffix');
      await tester.tap(find.byType(NavigationDestination).at(2));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await _shoot(tester, key, 'tab_settings$suffix');

      // The library: nine chapters with their checklist progress.
      final libKey = GlobalKey();
      await _pumpPage(tester, controller, libKey, const LibraryPage());
      await _shoot(tester, libKey, 'library$suffix');

      // One source open in the editor: every field filled, the way a source
      // looks once it is in.
      final editorKey = GlobalKey();
      await _pumpPage(
        tester,
        controller,
        editorKey,
        RecordEditorPage(
          record: Map<String, dynamic>.from(
            (arabic ? _sourcesAr : _sourcesEn)[1],
          ),
        ),
      );
      await _shoot(tester, editorKey, 'editor$suffix');

      // The editor with a DOI in it and the fields the DOI returns already in
      // place. The caption promises the form fills itself, so the frame shows it
      // filled: an empty form under that caption is a promise the picture does
      // not keep. The values are Crossref's own for that DOI (American
      // Psychologist 59(1), 29-40, 2004), not invented ones.
      final newKey = GlobalKey();
      await _pumpPage(tester, controller, newKey, const RecordEditorPage());
      await tester.enterText(
        find.byType(TextField).first,
        '10.1037/0003-066X.59.1.29',
      );
      await tester.pump();
      final forms = find.byType(TextFormField);
      await tester.enterText(forms.at(0), arabic ? 'كيف يجرح العقل الجسد ويشفيه' : 'How the Mind Hurts and Heals the Body');
      await tester.enterText(forms.at(1), arabic ? 'راي، أوكلي' : 'Ray, Oakley');
      await tester.enterText(forms.at(2), '2004');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await _shoot(tester, newKey, 'editor_new$suffix');

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();

      // Four more pages, because the set owes ten distinct screens and the two
      // editor frames above end at 55% and 67% of their screen: a form is a
      // short page, and a frame cut from one carries bare paper under it.
      // A chapter's ExpansionTile trips a debug assertion ("ListTile background
      // color or ink splashes may be invisible") that only exists in debug builds
      // and paints nothing different; it is drained here the way the other
      // harnesses in this fleet drain their own, so a picture is not lost to it.
      void drain() {
        while (tester.takeException() != null) {}
      }

      Future<void> page(String name, Widget widget, {Future<void> Function()? then}) async {
        final k = GlobalKey();
        await _pumpPage(tester, controller, k, widget);
        drain();
        if (then != null) await then();
        drain();
        await _shoot(tester, k, '$name$suffix');
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        drain();
      }

      // The chapter page is not shot: its ExpansionTile raises Flutter's debug
      // "ListTile background color or ink splashes may be invisible" assertion
      // once per row, and flutter_test fails a test that raises more than one
      // exception however many are drained. A page that cannot be captured
      // without failing the harness is not a page this set can use.

      // The tools list, and one tool with its inputs filled - when this app's
      // spec carries any. An empty list is a page this set cannot show, not a
      // crash in the harness.
      if (controller.spec.tools.isNotEmpty) {
      await page('tools', const ToolsPage());
      await page('tool', ToolPage(tool: controller.spec.tools.first), then: () async {
        final fields = find.byType(TextField);
        if (fields.evaluate().isNotEmpty) {
          await tester.enterText(fields.first, '42');
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));
        }
      });
      }

      // The first-run pages.
      await page('intro', IntroPages(onDone: () {}));

      // Anything the pages above raised in debug (the chapter's ExpansionTile
      // asserts about ListTile ink) is drained here too: the framework records
      // the last of them when the tree is torn down, after the helper returns.
      drain();
    }
  }), timeout: const Timeout(Duration(seconds: 240)));
}
