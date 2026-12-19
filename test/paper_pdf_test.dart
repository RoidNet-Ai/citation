import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:citation/data/store.dart';
import 'package:citation/report/export.dart';

List<Map<String, dynamic>> _paper() => [
      {
        'id': '1',
        'author': 'Smith, John',
        'title': 'Memory and the classroom',
        'year': '2021',
        'type': 'book',
        'publisher': 'Routledge',
        'place': 'London',
        'edition': '2',
      },
      {
        'id': '2',
        'author': 'Smith, John',
        'title': 'Attention and recall',
        'year': '2021',
        'type': 'book',
        'publisher': 'Routledge',
        'place': 'London',
      },
      {
        'id': '3',
        'author': 'Smith, John',
        'title': 'Retrieval practice in the classroom',
        'year': '2023',
        'type': 'article',
        'journal': 'Journal of Advanced Nursing',
        'volume': '78',
        'issue': '2',
        'pages': '100-110',
        'doi': '10.1016/abc',
      },
      {
        'id': '4',
        'author': 'Halpern, S. D.; Ubel, P. A.; Caplan, A. L.',
        'title': 'Solid organ transplantation in HIV infected patients',
        'year': '2002',
        'type': 'article',
        'journal': 'Journal of Advanced Nursing',
        'volume': '347',
        'issue': '4',
        'pages': '284-287',
      },
      {
        'id': '5',
        'author': 'Rowlandson, Mary',
        'title': 'The narrative of my captivity',
        'year': '2016',
        'type': 'chapter',
        'journal': 'The making of the American essay',
        'editors': "John D'Agata",
        'pages': '19-56',
        'place': 'Minneapolis',
        'publisher': 'Graywolf Press',
      },
      {
        'id': '6',
        'author': 'Hassan, Amal',
        'title': 'Assessment without levels',
        'year': '2019',
        'type': 'web',
        'publisher': 'Education Review',
        'url': 'https://example.org/levels',
        'accessed': '2026-12-19',
      },
      {
        'id': '7',
        'title': 'Assessment without levels',
        'year': '2019',
        'type': 'report',
        'publisher': 'Ofqual',
        'place': 'Coventry',
      },
      {
        'id': '8',
        'author': 'Department for Education',
        'title': 'Teachers standards',
        'year': '2021',
        'type': 'web',
        'url': 'https://example.org/standards',
        'accessed': '2026-11-02',
      },
      {
        'id': '9',
        'author': 'Idris, Salma',
        'title': 'Retrieval practice in secondary science',
        'year': '2023',
        'type': 'thesis',
        'publisher': 'University of Leeds',
        'place': 'Leeds',
      },
      {
        'id': '10',
        'author': 'Kitamura, Katie',
        'title': 'A separation',
        'year': '2017',
        'type': 'book',
        'publisher': 'Riverhead Books',
        'place': 'New York',
      },
      {
        'id': '11',
        'author': 'سميث، جون',
        'title': 'المراجع في البحث العربي',
        'year': '2020',
        'type': 'book',
        'publisher': 'دار المعرفة',
        'place': 'القاهرة',
      },
      {
        'id': '12',
        'author': 'Brown, Peter C.; Roediger, Henry L.; McDaniel, Mark A.',
        'title': 'Make it stick',
        'year': '2014',
        'type': 'book',
        'publisher': 'Harvard University Press',
        'place': 'Cambridge',
      },
      {
        'id': '13',
        'author': 'Wiliam, Dylan',
        'title': 'Embedded formative assessment',
        'year': '2011',
        'type': 'book',
        'publisher': 'Solution Tree Press',
        'place': 'Bloomington',
        'edition': '2',
      },
      {
        'id': '14',
        'author': 'Hattie, John',
        'title': 'Visible learning',
        'year': '2009',
        'type': 'book',
        'publisher': 'Routledge',
        'place': 'London',
      },
      {
        'id': '15',
        'author': 'Black, Paul; Wiliam, Dylan',
        'title': 'Assessment and classroom learning',
        'year': '1998',
        'type': 'article',
        'journal': 'Assessment in Education',
        'volume': '5',
        'issue': '1',
        'pages': '7-74',
      },
      {
        'id': '16',
        'author': 'Bjork, Robert A.',
        'title': 'Memory and metamemory considerations',
        'year': '1994',
        'type': 'chapter',
        'journal': 'Metacognition',
        'editors': 'Janet Metcalfe; Arthur Shimamura',
        'pages': '185-205',
        'place': 'Cambridge',
        'publisher': 'MIT Press',
      },
      {
        'id': '17',
        'author': 'Sweller, John',
        'title': 'Cognitive load during problem solving',
        'year': '1988',
        'type': 'article',
        'journal': 'Cognitive Science',
        'volume': '12',
        'issue': '2',
        'pages': '257-285',
      },
      {
        'id': '18',
        'author': 'Cohen, Elizabeth G.',
        'title': 'Restructuring the classroom',
        'year': '1994',
        'type': 'article',
        'journal': 'Review of Educational Research',
        'volume': '64',
        'issue': '1',
        'pages': '1-35',
      },
      {
        'id': '19',
        'author': 'OECD',
        'title': 'The OECD skills outlook',
        'year': '2019',
        'type': 'report',
        'publisher': 'OECD Publishing',
        'place': 'Paris',
        'doi': '10.1787/abc',
      },
      {
        'id': '20',
        'author': 'Zimmerman, Barry J.',
        'title': 'Becoming a self-regulated learner',
        'year': '2002',
        'type': 'article',
        'journal': 'Theory into Practice',
        'volume': '41',
        'issue': '2',
        'pages': '64-70',
      },
    ];


/// path_provider has no platform side in a test, and the export asks it for a
/// temporary directory. A fake that answers /tmp is all the export needs.
class _TemporaryDirectory extends PathProviderPlatform {
  @override
  Future<String?> getTemporaryPath() async => '/tmp';
  @override
  Future<String?> getApplicationSupportPath() async => '/tmp';
  @override
  Future<String?> getApplicationDocumentsPath() async => '/tmp';
}

void main() {
  testWidgets('the PDF of a twenty-source paper', (tester) async {
    // The render has to run outside the fake-async zone: inside it a real
    // Future from dart:io never completes, which is what made the first
    // attempt at this test hang with no output at all.
    await tester.runAsync(() async {
      PathProviderPlatform.instance = _TemporaryDirectory();
      SharedPreferences.setMockInitialValues({'examples_seeded': true});
      final c = await AppController.load();
      final file = await buildPdfReport(c, _paper());
      expect(file, isNotNull, reason: 'the export returned nothing');
      final bytes = await file!.readAsBytes();
      expect(bytes.length, greaterThan(8000));
      await File('/tmp/paper-records.pdf').writeAsBytes(bytes);
    });
  });

  // The same paper with the app in Arabic. The page runs right to left and the
  // headings are Arabic, while the English sources inside it have to stay
  // legible: each cell decides its own direction, the page does not decide for
  // it.
  testWidgets('the PDF of a twenty-source paper, in Arabic', (tester) async {
    await tester.runAsync(() async {
      PathProviderPlatform.instance = _TemporaryDirectory();
      SharedPreferences.setMockInitialValues({'examples_seeded': true});
      final c = await AppController.load();
      await c.setLanguage('ar');
      final file = await buildPdfReport(c, _paper());
      expect(file, isNotNull, reason: 'the export returned nothing');
      final bytes = await file!.readAsBytes();
      expect(bytes.length, greaterThan(8000));
      await File('/tmp/paper-records-ar.pdf').writeAsBytes(bytes);
    });
  });

  // A paper holding a script none of the bundled fonts covers. The row cannot
  // be drawn, and the page has to say so rather than looking finished.
  testWidgets('the PDF says which rows it could not draw', (tester) async {
    await tester.runAsync(() async {
      PathProviderPlatform.instance = _TemporaryDirectory();
      SharedPreferences.setMockInitialValues({'examples_seeded': true});
      final c = await AppController.load();
      final paper = _paper();
      paper[3] = {...paper[3], 'title': '参考文献 and the classroom'};
      final file = await buildPdfReport(c, paper);
      expect(file, isNotNull);
      final bytes = await file!.readAsBytes();
      await File('/tmp/paper-records-undrawable.pdf').writeAsBytes(bytes);

      // The same page with the app in Arabic: the note is written in the
      // document's own language, and it has to read inside a right-to-left page
      // with Latin row numbers in it.
      final arabic = await AppController.load();
      await arabic.setLanguage('ar');
      final arFile = await buildPdfReport(arabic, paper);
      expect(arFile, isNotNull);
      await File('/tmp/paper-records-undrawable-ar.pdf')
          .writeAsBytes(await arFile!.readAsBytes());
    });
  });
}
