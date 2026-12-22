import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:citation/app.dart';
import 'package:citation/core/l10n.dart';
import 'package:citation/data/store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every English key has an Arabic line', () {
    final en = baseStrings['en']!;
    final ar = baseStrings['ar']!;
    for (final key in en.keys) {
      expect(ar.containsKey(key), isTrue, reason: 'missing Arabic for $key');
      expect(ar[key]!.trim().isEmpty, isFalse, reason: 'empty Arabic for $key');
    }
  });

  test('arabic-indic digits are rewritten', () {
    expect(latinDigits('\u0661\u0662\u0663'), '123');
  });

  test('strings interpolate arguments', () {
    final l = L('en', baseStrings['en']!);
    expect(l.tn('recordsCount', 7), contains('7'));
  });

  test('a counted noun takes the form its count asks for', () {
    final en = L('en', baseStrings['en']!);
    final ar = L('ar', baseStrings['ar']!);
    expect(en.tn('recordsCount', 1), '1 record');
    expect(en.tn('recordsCount', 7), '7 records');
    expect(ar.tn('recordsCount', 1), 'سجل واحد');
    expect(ar.tn('recordsCount', 2), 'سجلان');
    expect(ar.tn('recordsCount', 7), '7 سجلات');
    expect(ar.tn('recordsCount', 15), '15 سجلاً');
    expect(ar.tn('dueIn', 3), 'بعد 3 أيام');
    expect(ar.tn('dueIn', 12), 'بعد 12 يوماً');
    expect(ar.tn('itemsCount', 2), 'عنصران');
    // The preview's count line is a counted phrase too: it used to print the
    // plural for every count, so one source read "1 مصادر".
    expect(en.tn('sourcesCount', 1), '1 source');
    expect(en.tn('sourcesCount', 3), '3 sources');
    expect(ar.tn('sourcesCount', 1), 'مصدر واحد');
    expect(ar.tn('sourcesCount', 2), 'مصدران');
    expect(ar.tn('sourcesCount', 3), '3 مصادر');
    expect(ar.tn('sourcesCount', 12), '12 مصدراً');
  });

  // One boot for the whole widget test. Loading the app twice in one isolate is
  // what the runner's asset hang shows up on (see docs/testing-notes.md): the
  // first load returns, the second never does. Everything a screen test needs
  // therefore runs off the one controller.
  testWidgets('the app opens, and every style renders without overflow', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final controller = await AppController.load();
    expect(controller.spec.id.isNotEmpty, isTrue);
    expect(controller.spec.fields.isNotEmpty, isTrue);
    expect(controller.content.chapters.isNotEmpty, isTrue);
    expect(controller.content.taskCount > 0, isTrue);

    tester.view.physicalSize = const Size(1170, 4800);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(RoidApp(controller: controller));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(Scaffold), findsWidgets);
    expect(tester.takeException(), isNull);

    for (final style in [
      'MLA 9',
      'Harvard',
      'Chicago 17',
      'IEEE',
      'APA 7',
      'AMA 11',
      'Vancouver',
      'Turabian 9',
    ]) {
      await tester.tap(find.text(style).first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        tester.takeException(),
        isNull,
        reason: 'the $style surface threw while laying out',
      );
    }
  });

  test('term weight split counts each assignment once and splits partial terms', () {
    final records = <Map<String, dynamic>>[
      // One assignment, two students: the weight counts once, not twice.
      {'id': '1', 'assignment': 'Quiz 1', 'weight': 30, 'score': 90, 'graded': true},
      {'id': '2', 'assignment': 'Quiz 1', 'weight': 30, 'score': 80, 'graded': true},
      // Still to grade: its weight has to land on the remaining side.
      {'id': '3', 'assignment': 'Final', 'weight': 70, 'score': null, 'graded': false},
    ];
    final split = termWeightSplit(records);
    expect(split.decided, 30);
    expect(split.remaining, 70);
    expect(split.decided / (split.decided + split.remaining) * 100, 30);
  });
}
