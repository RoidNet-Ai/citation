import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:citation/app.dart';
import 'package:citation/data/store.dart';

// A word with no Latin letter in it - every word of an Arabic title, or a bare
// year in an English one - used to crash the reference preview, because the
// title-case check cut the word up by its Latin letters before asking whether
// it had any. These titles go through the whole screen, in every style, the way
// a student's own paper does.
const _titles = <String>[
  'المراجع في البحث العربي', // every word is Arabic
  'المراجع', // one Arabic word
  'المراجع، في البحث', // Arabic with its own punctuation
  '2023', // nothing but a number
  '(2023)', // a number in brackets
  'Smith 2023', // a Latin name and a bare year
  'المراجع 2023 Smith', // a year between the two scripts
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // One boot for the whole file: a second load in the same isolate hangs.
  testWidgets('a title with no Latin letters opens in every style', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final c = await AppController.load();

    tester.view.physicalSize = const Size(1170, 4800);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(RoidApp(controller: c));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);

    for (final title in _titles) {
      await c.replaceAll([
        {
          'id': '1',
          'title': title,
          'author': 'Smith, John',
          'year': '2023',
          'type': 'article',
          'journal': 'Journal of Advanced Nursing',
        },
      ]);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(
        tester.takeException(),
        isNull,
        reason: 'the preview threw on the title "$title"',
      );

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
        await tester.pump(const Duration(milliseconds: 200));
        expect(
          tester.takeException(),
          isNull,
          reason: 'the preview threw on "$title" in $style',
        );
      }
    }
  });
}
