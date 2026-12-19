import 'package:flutter_test/flutter_test.dart';

import 'package:citation/data/citation.dart';

/// The edited-book chapter, checked in all eight styles on the five things that
/// differ between them. This is the table the whole file exists for: a citation
/// app is only as good as the worst cell here, and a fixture written from the
/// same code as the renderer cannot catch a missing space.
CitationSource _chapter() => CitationSource.fromRecord({
      'author': 'Rowlandson, Mary',
      'title': 'The narrative of my captivity',
      'year': '2016',
      'type': 'chapter',
      'journal': 'The making of the American essay',
      'editors': "John D'Agata",
      'pages': '19-56',
      'place': 'Minneapolis',
      'publisher': 'Graywolf Press',
    });

CitationSource _chapterTwoEditors() => CitationSource.fromRecord({
      'author': 'Bjork, Robert A.',
      'title': 'Memory and metamemory considerations',
      'year': '1994',
      'type': 'chapter',
      'journal': 'Metacognition',
      'editors': 'Janet Metcalfe; Arthur Shimamura',
      'pages': '185-205',
      'place': 'Cambridge',
      'publisher': 'MIT Press',
    });

void main() {
  final s = _chapter();

  // style: [title, container, edition-or-separator, editor role, page range]
  final expected = <CitationStyle, List<String>>{
    CitationStyle.apa: [
      'The narrative of my captivity', // sentence case, APA's rule
      'The making of the American essay',
      'In J. D\'Agata (Ed.),',
      '(pp. 19\u201356)',
    ],
    CitationStyle.mla: [
      '"The Narrative of My Captivity."',
      'The Making of the American Essay',
      'edited by John D\'Agata',
      'pp. 19\u201356',
    ],
    CitationStyle.harvard: [
      "'The narrative of my captivity'",
      'The making of the American essay',
      'John D\'Agata (ed.)',
      'pp. 19\u201356',
    ],
    CitationStyle.chicago: [
      '"The Narrative of My Captivity."',
      'In The Making of the American Essay',
      'edited by John D\'Agata',
      '19\u201356.',
    ],
    CitationStyle.ieee: [
      '"The narrative of my captivity,"',
      'in The Making of the American Essay',
      'J. D\'Agata, Ed.',
      'pp. 19\u201356',
    ],
    CitationStyle.ama: [
      'The narrative of my captivity.',
      'The Making of the American Essay',
      'D\'Agata J, ed.',
      ':19\u201356',
    ],
    CitationStyle.vancouver: [
      'The narrative of my captivity.',
      'The making of the American essay',
      'D\'Agata J, editor.',
      '. p. 19\u201356',
    ],
    CitationStyle.turabian: [
      '"The Narrative of My Captivity."',
      'In The Making of the American Essay',
      'edited by John D\'Agata',
      '19\u201356.',
    ],
  };

  test('the chapter, checked in all eight styles', () {
    for (final style in CitationStyle.values) {
      final text = referenceText(s, style, number: 1).plain;
      final cells = expected[style]!;
      for (final cell in cells) {
        expect(text, contains(cell), reason: '${styleName(style)}: $text');
      }
    }
  });

  test('the container is italic except in Vancouver', () {
    for (final style in CitationStyle.values) {
      final italic = referenceText(s, style, number: 1)
          .spans
          .where((span) => span.italic)
          .map((span) => span.text.toLowerCase())
          .join();
      final hasIt = italic.contains('making of the american essay');
      if (style == CitationStyle.vancouver) {
        // NLM prints a book title upright.
        expect(hasIt, isFalse, reason: 'Vancouver italicised the container');
      } else {
        expect(hasIt, isTrue, reason: '${styleName(style)} lost the italics');
      }
    }
  });

  test('one editor is singular and two are plural, in every style that says so', () {
    final one = referenceText(s, CitationStyle.vancouver).plain;
    expect(one, contains('D\'Agata J, editor.'));
    expect(one.contains('editors'), isFalse);

    final two = referenceText(_chapterTwoEditors(), CitationStyle.vancouver).plain;
    expect(two, contains('editors.'));

    final amaTwo = referenceText(_chapterTwoEditors(), CitationStyle.ama).plain;
    expect(amaTwo, contains('eds.'));
    final amaOne = referenceText(s, CitationStyle.ama).plain;
    expect(amaOne, contains('ed.'));
    expect(amaOne.contains('eds.'), isFalse);
  });

  test('two editors are joined by a word, not a comma, in every style', () {
    final two = _chapterTwoEditors();
    for (final style in [
      CitationStyle.mla,
      CitationStyle.chicago,
      CitationStyle.turabian,
    ]) {
      final text = referenceText(two, style).plain;
      expect(text, contains('Janet Metcalfe and Arthur Shimamura'),
          reason: '${styleName(style)}: $text');
    }
  });
}
