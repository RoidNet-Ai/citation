import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:citation/data/citation.dart';

/// A paper with twenty sources, which is where an export stops being a demo:
/// numbered styles have to keep their numbering, author-year styles have to
/// sort, and two works by one author in one year are where a formatter shows
/// whether it has thought about the list or only about the entry.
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

void main() {
  final sources = _paper().map(CitationSource.fromRecord).toList();

  test('twenty sources, eight styles, and every list is twenty entries', () {
    expect(sources.length, 20);
    final out = StringBuffer();
    for (final style in CitationStyle.values) {
      final text = bibliographyText(sources, style);
      final blocks = text.split('\n\n');
      expect(blocks.length, 20, reason: '${styleName(style)} lost an entry');
      final bad = <String>[];
      for (final block in blocks) {
        if (block.trim().isEmpty) bad.add('blank');
        if (block.contains('  ')) bad.add('double space: $block');
        if (block.contains('..')) bad.add('double stop: $block');
        if (block.contains(', ,')) bad.add('double comma: $block');
      }
      expect(bad, isEmpty, reason: '${styleName(style)}\n${bad.join('\n')}');
      out.writeln('===== ${styleName(style)} =====');
      out.writeln(text);
      out.writeln();
    }
    File('/tmp/paper-eight-styles.txt').writeAsStringSync(out.toString());
  });

  test('a numbered style numbers from one to twenty in the order added', () {
    for (final style in [
      CitationStyle.ieee,
      CitationStyle.ama,
      CitationStyle.vancouver,
    ]) {
      final blocks = bibliographyText(sources, style).split('\n\n');
      // IEEE marks the number with brackets, AMA and Vancouver with a stop.
      final open = style == CitationStyle.ieee ? '[' : '';
      final close = style == CitationStyle.ieee ? '] ' : '. ';
      for (var i = 0; i < blocks.length; i++) {
        expect(
          blocks[i],
          startsWith('$open${i + 1}$close'),
          reason: '${styleName(style)} entry ${i + 1} is out of order',
        );
      }
    }
  });

  test('an author-year style sorts by family name', () {
    for (final style in [
      CitationStyle.apa,
      CitationStyle.mla,
      CitationStyle.harvard,
      CitationStyle.chicago,
      CitationStyle.turabian,
    ]) {
      final order = bibliographyOrder(sources, style);
      final families = order
          .map((i) => sources[i].hasAuthor
              ? sources[i].authors.first.sortKey()
              : sources[i].title.toLowerCase())
          .toList();
      final sorted = [...families]..sort();
      expect(families, sorted, reason: styleName(style));
    }
  });

  test('two works by one author in one year take a and b, in list order', () {
    final apa = bibliographyText(sources, CitationStyle.apa).split('\n\n');
    final smith = apa.where((b) => b.startsWith('Smith, J.')).toList();
    expect(smith.length, 3);
    // Sorted by year, then title: 2021 Attention, 2021 Memory, 2023 Retrieval.
    expect(smith[0], contains('Attention and recall'));
    expect(smith[1], contains('Memory and the classroom'));
    expect(smith[2], contains('Retrieval practice'));
    // The letter follows that order, not the order the records were added.
    expect(smith[0], contains('(2021a)'));
    expect(smith[1], contains('(2021b)'));
    expect(smith[2], contains('(2023)'));
    expect(smith[2].contains('2023a'), isFalse);
  });

  test('the letter is in the in-text citation too, and in every author-year style', () {
    // Chicago's in-text form is a note number, so its letter lives in the list.
    for (final style in [
      CitationStyle.apa,
      CitationStyle.harvard,
      CitationStyle.turabian,
    ]) {
      final letters = yearSuffixes(sources, style);
      // Index 1 is Attention, index 0 is Memory: list order decides.
      expect(letters[1], 'a', reason: styleName(style));
      expect(letters[0], 'b', reason: styleName(style));
      final first = inTextCitation(sources[1], style, letter: letters[1]).plain;
      final second = inTextCitation(sources[0], style, letter: letters[0]).plain;
      expect(first, contains('2021a'), reason: styleName(style));
      expect(second, contains('2021b'), reason: styleName(style));
    }
  });

  test('Harvard closes the title before the edition', () {
    final harvard = bibliographyText(sources, CitationStyle.harvard);
    expect(harvard.contains('Memory and the classroom. 2nd ed. London'), isTrue);
  });

  test('Chicago keeps the edition apart from the place, and headlines the book', () {
    final chicago = bibliographyText(sources, CitationStyle.chicago);
    // A space after "2nd ed." - it closes with a full stop and Chicago puts a
    // space before the place.
    expect(chicago.contains('2nd ed. London: Routledge'), isTrue);
    expect(chicago.contains('2nd ed.London'), isFalse);
    expect(chicago.contains('2nd ed.Bloomington'), isFalse);
    // The book that holds a chapter is a title: headline case, like the chapter.
    expect(
      chicago.contains('In The Making of the American Essay'),
      isTrue,
      reason: 'the container title is sentence case',
    );
  });

  test('Chicago carries the letter in its list', () {
    final chicago =
        bibliographyText(sources, CitationStyle.chicago).split('\n\n');
    // Chicago prints the given name in full, so the entry opens "Smith, John."
    final smith = chicago.where((b) => b.startsWith('Smith, John.')).toList();
    expect(smith.length, 3);
    expect(smith[0], contains('2021a'));
    expect(smith[1], contains('2021b'));
  });

  test('a numbered style carries no letter, and a typed letter is not doubled', () {
    for (final style in [
      CitationStyle.ieee,
      CitationStyle.ama,
      CitationStyle.vancouver,
      CitationStyle.mla,
    ]) {
      expect(yearSuffixes(sources, style).every((l) => l.isEmpty), isTrue,
          reason: styleName(style));
    }
    final typed = CitationSource.fromRecord({
      'author': 'Smith, John',
      'title': 'Memory and the classroom',
      'year': '2021a',
      'type': 'book',
      'publisher': 'Routledge',
    });
    expect(
      referenceText(typed, CitationStyle.apa, letter: 'b').plain,
      contains('(2021a)'),
    );
  });
}
