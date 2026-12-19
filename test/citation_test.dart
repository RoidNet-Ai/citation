import 'package:flutter_test/flutter_test.dart';

import 'package:citation/data/citation.dart';

CitationSource _source({
  String author = '',
  String title = '',
  String year = '',
  String type = 'book',
  String journal = '',
  String publisher = '',
  String place = '',
  String volume = '',
  String issue = '',
  String pages = '',
  String doi = '',
  String url = '',
  String accessed = '',
  String edition = '',
  String editors = '',
}) {
  return CitationSource.fromRecord({
    'author': author,
    'title': title,
    'year': year,
    'type': type,
    'journal': journal,
    'publisher': publisher,
    'place': place,
    'volume': volume,
    'issue': issue,
    'pages': pages,
    'doi': doi,
    'url': url,
    'accessed': accessed,
    'edition': edition,
    'editors': editors,
  });
}

void main() {
  group('names', () {
    test('inverted and natural forms come from one string', () {
      final names = parseNames('Smith, John');
      expect(names.single.family, 'Smith');
      expect(names.single.given, 'John');
      expect(names.single.inverted(), 'Smith, J.');
      expect(names.single.natural(), 'J. Smith');
      expect(names.single.invertedFull(), 'Smith, John');
    });

    test('a name written the other way round is still read right', () {
      final names = parseNames('John Smith');
      expect(names.single.family, 'Smith');
      expect(names.single.given, 'John');
    });

    test('initials already written are not doubled', () {
      final names = parseNames('Smith, J. K.');
      expect(names.single.initials(), 'J. K.');
      expect(names.single.inverted(), 'Smith, J. K.');
    });

    test('several names split on semicolon, and, ampersand and Arabic comma', () {
      expect(parseNames('Smith, J.; Jones, K.').length, 2);
      expect(parseNames('Smith, J. and Jones, K.').length, 2);
      expect(parseNames('Smith, J. & Jones, K.').length, 2);
      expect(parseNames('سميث، ج.').single.family, 'سميث');
    });

    test('a particle stays with the family name', () {
      final names = parseNames('van der Berg, Jan');
      expect(names.single.family, 'van der Berg');
    });
  });

  group('APA 7', () {
    test('a book', () {
      final s = _source(
        author: 'Smith, J.',
        title: 'Memory and the classroom',
        year: '2021',
        publisher: 'Routledge',
      );
      expect(
        referenceText(s, CitationStyle.apa).plain,
        'Smith, J. (2021). Memory and the classroom. Routledge.',
      );
    });

    test('a journal article carries volume, issue, pages and the DOI', () {
      final s = _source(
        author: 'Idris, S.',
        title: 'Retrieval practice in secondary science',
        year: '2023',
        type: 'article',
        journal: 'Journal of Learning',
        volume: '12',
        issue: '3',
        pages: '45-52',
        doi: '10.1000/xyz123',
      );
      expect(
        referenceText(s, CitationStyle.apa).plain,
        'Idris, S. (2023). Retrieval practice in secondary science. '
        'Journal of Learning, 12(3), 45\u201352. https://doi.org/10.1000/xyz123.',
      );
    });

    test('two authors take an ampersand, three take et al. in text', () {
      final two = _source(
        author: 'Smith, J.; Jones, K.',
        title: 'Memory',
        year: '2021',
      );
      expect(referenceText(two, CitationStyle.apa).plain, startsWith('Smith, J., & Jones, K. (2021).'));
      expect(
        inTextCitation(two, CitationStyle.apa).plain,
        '(Smith & Jones, 2021)',
      );

      final three = _source(
        author: 'Smith, J.; Jones, K.; Brown, B.',
        title: 'Memory',
        year: '2021',
      );
      expect(
        inTextCitation(three, CitationStyle.apa).plain,
        '(Smith et al., 2021)',
      );
      expect(
        inTextCitation(three, CitationStyle.apa, narrative: true).plain,
        'Smith et al. (2021)',
      );
    });

    test('a page number lands inside the bracket', () {
      final s = _source(author: 'Smith, J.', title: 'Memory', year: '2021');
      expect(
        inTextCitation(s, CitationStyle.apa, page: '45').plain,
        '(Smith, 2021, p. 45)',
      );
    });

    test('a chapter names its own author, then the editors', () {
      final s = _source(
        author: 'Hassan, A.',
        title: 'Assessment without levels',
        year: '2019',
        type: 'chapter',
        journal: 'Rethinking assessment',
        editors: 'Brown, B.; Clark, C.',
        pages: '3-13',
        publisher: 'Sage',
      );
      expect(
        referenceText(s, CitationStyle.apa).plain,
        'Hassan, A. (2019). Assessment without levels. In B. Brown, C. Clark (Ed.), '
        'Rethinking assessment (pp. 3\u201313). Sage.',
      );
    });

    test('a second edition is named after the title', () {
      final s = _source(
        author: 'Smith, J.',
        title: 'Memory and the classroom',
        year: '2021',
        publisher: 'Routledge',
        edition: '2',
      );
      expect(
        referenceText(s, CitationStyle.apa).plain,
        'Smith, J. (2021). Memory and the classroom (2nd ed.). Routledge.',
      );
    });

    test('no author moves the title into the author slot, no year prints n.d.', () {
      final s = _source(title: 'Assessment without levels', publisher: 'Ofqual');
      expect(
        referenceText(s, CitationStyle.apa).plain,
        'Assessment without levels. (n.d.). Ofqual.',
      );
    });
  });

  group('MLA 9', () {
    test('a book', () {
      final s = _source(
        author: 'Smith, John',
        title: 'Memory and the classroom',
        year: '2021',
        publisher: 'Routledge',
      );
      expect(
        referenceText(s, CitationStyle.mla).plain,
        'Smith, John. Memory and the classroom. Routledge, 2021.',
      );
    });

    test('an article is quoted, its container italic, its pages printed', () {
      final s = _source(
        author: 'Smith, John',
        title: 'Retrieval practice',
        year: '2023',
        type: 'article',
        journal: 'Journal of Learning',
        volume: '12',
        issue: '3',
        pages: '45-52',
      );
      expect(
        referenceText(s, CitationStyle.mla).plain,
        'Smith, John. "Retrieval practice." Journal of Learning, vol. 12, no. 3, '
        '2023, pp. 45\u201352.',
      );
    });

    test('the bracket is author and page, with no comma and no year', () {
      final s = _source(author: 'Smith, John', title: 'Retrieval', year: '2023');
      expect(inTextCitation(s, CitationStyle.mla, page: '45').plain, '(Smith 45)');
      expect(
        inTextCitation(s, CitationStyle.mla, page: '45', narrative: true).plain,
        'Smith (45)',
      );
    });

    test('three authors become et al. from the first one', () {
      final s = _source(
        author: 'Smith, John; Jones, Kate; Brown, Ben',
        title: 'Retrieval',
        year: '2023',
      );
      expect(
        referenceText(s, CitationStyle.mla).plain,
        startsWith('Smith, John, et al.'),
      );
      expect(inTextCitation(s, CitationStyle.mla).plain, '(Smith et al.)');
    });

    test('a web page prints the access date, not a retrieval sentence', () {
      final s = _source(
        author: 'Hassan, Amal',
        title: 'Assessment without levels',
        year: '2019',
        type: 'web',
        publisher: 'Education Review',
        url: 'https://example.org/levels',
        accessed: '2026-12-19',
      );
      expect(
        referenceText(s, CitationStyle.mla).plain,
        'Hassan, Amal. "Assessment without levels." Education Review, 2019, '
        'https://example.org/levels. Accessed December 19, 2026.',
      );
    });
  });

  group('Harvard', () {
    test('a book with place and publisher', () {
      final s = _source(
        author: 'Smith, J.',
        title: 'Memory and the classroom',
        year: '2021',
        place: 'London',
        publisher: 'Routledge',
      );
      expect(
        referenceText(s, CitationStyle.harvard).plain,
        'Smith, J. (2021) Memory and the classroom. London: Routledge.',
      );
    });

    test('a web page says where it is and when it was read', () {
      final s = _source(
        author: 'Hassan, A.',
        title: 'Assessment without levels',
        year: '2019',
        type: 'web',
        publisher: 'Education Review',
        url: 'https://example.org/levels',
        accessed: '2026-12-19',
      );
      expect(
        referenceText(s, CitationStyle.harvard).plain,
        'Hassan, A. (2019) Assessment without levels. Available at: '
        'https://example.org/levels (Accessed: December 19, 2026).',
      );
    });

    test('no date is written, not guessed', () {
      final s = _source(
        author: 'Hassan, A.',
        title: 'Assessment without levels',
        publisher: 'Education Review',
      );
      expect(
        referenceText(s, CitationStyle.harvard).plain,
        startsWith('Hassan, A. (no date)'),
      );
    });
  });

  group('Chicago', () {
    test('a bibliography entry', () {
      final s = _source(
        author: 'Smith, John',
        title: 'Memory and the classroom',
        year: '2021',
        place: 'London',
        publisher: 'Routledge',
      );
      expect(
        referenceText(s, CitationStyle.chicago).plain,
        'Smith, John. Memory and the classroom. London: Routledge, 2021.',
      );
    });

    test('a journal article prints volume, issue and year its own way', () {
      final s = _source(
        author: 'Smith, John',
        title: 'Retrieval practice',
        year: '2023',
        type: 'article',
        journal: 'Journal of Learning',
        volume: '12',
        issue: '3',
        pages: '45-52',
      );
      expect(
        referenceText(s, CitationStyle.chicago).plain,
        'Smith, John. "Retrieval practice." Journal of Learning 12, no. 3 (2023): '
        '45\u201352.',
      );
    });

    test('the note is the full form, with the page', () {
      final s = _source(
        author: 'Smith, John',
        title: 'Memory and the classroom',
        year: '2021',
        place: 'London',
        publisher: 'Routledge',
      );
      expect(
        chicagoNote(s, number: 1, page: '45').plain,
        '1. John Smith, Memory and the classroom (London: Routledge, 2021), 45.',
      );
    });

    test('the in-text pointer is the note number', () {
      final s = _source(author: 'Smith, John', title: 'Memory', year: '2021');
      expect(inTextCitation(s, CitationStyle.chicago, number: 3).plain, '[3]');
    });
  });

  group('IEEE', () {
    test('a book, numbered, initials first', () {
      final s = _source(
        author: 'Smith, John',
        title: 'Memory and the classroom',
        year: '2021',
        place: 'London',
        publisher: 'Routledge',
      );
      expect(
        referenceText(s, CitationStyle.ieee, number: 1).plain,
        '[1] J. Smith, Memory and the classroom. London: Routledge, 2021.',
      );
    });

    test('an article with volume, issue, pages', () {
      final s = _source(
        author: 'Smith, John',
        title: 'Retrieval practice',
        year: '2023',
        type: 'article',
        journal: 'Journal of Learning',
        volume: '12',
        issue: '3',
        pages: '45-52',
      );
      expect(
        referenceText(s, CitationStyle.ieee, number: 2).plain,
        '[2] J. Smith, "Retrieval practice," Journal of Learning, vol. 12, no. 3, '
        'pp. 45\u201352, 2023.',
      );
    });

    test('the in-text pointer is the number', () {
      final s = _source(author: 'Smith, John', title: 'Memory', year: '2021');
      expect(inTextCitation(s, CitationStyle.ieee, number: 4).plain, '[4]');
    });
  });

  group('the list', () {
    final sources = [
      _source(author: 'Idris, S.', title: 'Retrieval practice', year: '2023', type: 'article', journal: 'Journal of Learning'),
      _source(author: 'Smith, J.', title: 'Memory and the classroom', year: '2021', publisher: 'Routledge'),
      _source(author: 'Smith, J.', title: 'Attention and recall', year: '2018', publisher: 'Routledge'),
      _source(title: 'Assessment without levels', year: '2019', publisher: 'Ofqual'),
    ];

    test('alphabetical by family name, then year, with the no-author title in place', () {
      final order = bibliographyOrder(sources, CitationStyle.apa);
      // Assessment (title, no author) sorts under A, before Idris.
      expect(order, [3, 0, 2, 1]);
    });

    test('IEEE keeps the order the sources were added', () {
      expect(bibliographyOrder(sources, CitationStyle.ieee), [0, 1, 2, 3]);
    });

    test('the pasted list is one block per entry, numbered only for IEEE', () {
      final apa = bibliographyText(sources, CitationStyle.apa);
      expect(apa.split('\n\n').length, 4);
      expect(apa.contains('[1]'), isFalse);
      final ieee = bibliographyText(sources, CitationStyle.ieee);
      expect(ieee.split('\n\n').first, startsWith('[1] '));
      expect(ieee.split('\n\n').last, startsWith('[4] '));
    });
  });

  group('what is missing is said, not hidden', () {
    test('a reference with no author and no year says both', () {
      final s = _source(title: 'Assessment without levels');
      final warnings = citationWarnings(s).map((w) => w.field).toList();
      expect(warnings, contains('author'));
      expect(warnings, contains('year'));
    });

    test('a DOI and a URL together say the DOI wins', () {
      final s = _source(
        author: 'Smith, J.',
        title: 'Retrieval',
        year: '2023',
        type: 'article',
        journal: 'Journal of Learning',
        doi: '10.1000/xyz',
        url: 'https://example.org/article',
      );
      final warnings = citationWarnings(s).map((w) => w.field).toList();
      expect(warnings, contains('doi'));
      expect(referenceText(s, CitationStyle.apa).plain, contains('https://doi.org/10.1000/xyz'));
      expect(referenceText(s, CitationStyle.apa).plain, isNot(contains('example.org')));
    });

    test('a DOI pasted as a doi.org link is not doubled', () {
      expect(normaliseDoi('https://doi.org/10.1000/xyz'), 'https://doi.org/10.1000/xyz');
      expect(normaliseDoi('doi:10.1000/xyz'), 'https://doi.org/10.1000/xyz');
      expect(normaliseDoi('10.1000/xyz'), 'https://doi.org/10.1000/xyz');
    });
  });

  group('italics land on the part that carries them', () {
    test('the book title is italic and the publisher is not', () {
      final s = _source(
        author: 'Smith, J.',
        title: 'Memory and the classroom',
        year: '2021',
        publisher: 'Routledge',
      );
      final ref = referenceText(s, CitationStyle.apa);
      final italic = ref.spans.where((span) => span.italic).map((s) => s.text).join();
      expect(italic, contains('Memory and the classroom'));
      expect(italic, isNot(contains('Routledge')));
    });

    test('an article title is not italic but its journal is', () {
      final s = _source(
        author: 'Smith, J.',
        title: 'Retrieval practice',
        year: '2023',
        type: 'article',
        journal: 'Journal of Learning',
      );
      final ref = referenceText(s, CitationStyle.apa);
      final italic = ref.spans.where((span) => span.italic).map((s) => s.text).join();
      expect(italic, contains('Journal of Learning'));
      expect(italic, isNot(contains('Retrieval practice')));
    });
  });

  group('one author, two works, one year', () {
    test('a year with a letter prints as written, in the list and in the text', () {
      final s = _source(author: 'Smith, J.', title: 'Memory', year: '2021a');
      expect(
        referenceText(s, CitationStyle.apa).plain,
        'Smith, J. (2021a). Memory.',
      );
      expect(inTextCitation(s, CitationStyle.apa).plain, '(Smith, 2021a)');
      expect(inTextCitation(s, CitationStyle.harvard).plain, '(Smith, 2021a)');
      expect(referenceText(s, CitationStyle.mla).plain, contains('2021a'));
    });

    test('two works by one author sort by the letter, then the title', () {
      final a = _source(author: 'Smith, J.', title: 'Attention', year: '2021a');
      final b = _source(author: 'Smith, J.', title: 'Memory', year: '2021b');
      final order = bibliographyOrder([b, a], CitationStyle.apa);
      expect(order, [1, 0]);
    });
  });

  test('a page range is printed with an en dash however it was typed', () {
    expect(normalisePages('45-52'), '45\u201352');
    expect(normalisePages('45 - 52'), '45\u201352');
    expect(normalisePages('45\u201352'), '45\u201352');
  });

  test('an edition written as a number becomes the ordinal every style prints', () {
    expect(editionLabel('2'), '2nd ed.');
    expect(editionLabel('3'), '3rd ed.');
    expect(editionLabel('11'), '11th ed.');
    expect(editionLabel('2nd ed.'), '2nd ed.');
  });
}
