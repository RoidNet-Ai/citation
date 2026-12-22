import 'package:flutter_test/flutter_test.dart';

import 'package:citation/data/citation.dart';
import 'package:citation/data/nlm.dart';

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
        // APA 7 stops at the link: no full stop after a DOI or a URL.
        'Journal of Learning, 12(3), 45\u201352. https://doi.org/10.1000/xyz123',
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
        'Hassan, A. (2019). Assessment without levels. In B. Brown & C. Clark (Eds.), '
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
        'Smith, John. Memory and the Classroom. Routledge, 2021.',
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
        'Smith, John. "Retrieval Practice." Journal of Learning, vol. 12, no. 3, '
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
        'Hassan, Amal. "Assessment without Levels." Education Review, 2019, '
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
        'Smith, John. Memory and the Classroom. London: Routledge, 2021.',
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
        'Smith, John. "Retrieval Practice." Journal of Learning 12, no. 3 (2023): '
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
        '1. John Smith, Memory and the Classroom (London: Routledge, 2021), 45.',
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

  group('AMA 11', () {
    test('a book: initials with no full stops, place, publisher, year', () {
      final s = _source(
        author: 'Smith, John',
        title: 'Memory and the classroom',
        year: '2021',
        place: 'London',
        publisher: 'Routledge',
      );
      expect(
        referenceText(s, CitationStyle.ama, number: 1).plain,
        '1. Smith J. Memory and the Classroom. London: Routledge; 2021.',
      );
    });

    test('an article: year, volume, issue and pages run together, then the DOI',
        () {
      final s = _source(
        author: 'Smith, John',
        title: 'Retrieval practice in the classroom',
        year: '2023',
        type: 'article',
        journal: 'Journal of Learning',
        volume: '12',
        issue: '3',
        pages: '45-52',
        doi: '10.1002/abc',
      );
      expect(
        referenceText(s, CitationStyle.ama, number: 2).plain,
        '2. Smith J. Retrieval practice in the classroom. Journal of Learning. '
        '2023;12(3):45\u201352. doi: 10.1002/abc',
      );
    });

    test('seven authors list the first three, then et al', () {
      final s = _source(
        author: 'One, A.; Two, B.; Three, C.; Four, D.; Five, E.; Six, F.; '
            'Seven, G.',
        title: 'A long study',
        year: '2020',
        type: 'article',
        journal: 'Journal of Learning',
      );
      final text = referenceText(s, CitationStyle.ama, number: 3).plain;
      expect(text, startsWith('3. One A, Two B, Three C, et al. '));
      expect(text.contains('Four D'), isFalse);
    });

    test('the journal is the italic part, the article title is not', () {
      final s = _source(
        author: 'Smith, John',
        title: 'Retrieval practice',
        year: '2023',
        type: 'article',
        journal: 'Journal of Learning',
      );
      final spans = referenceText(s, CitationStyle.ama).spans;
      final italic = spans.where((s) => s.italic).map((s) => s.text).join();
      expect(italic.trim(), 'Journal of Learning.');
      expect(spans.any((s) => s.italic && s.text.contains('Retrieval')), isFalse);
    });

    test('the in-text form is a raised number, not a bracket', () {
      final s = _source(author: 'Smith, John', title: 'Memory', year: '2021');
      expect(inTextCitation(s, CitationStyle.ama, number: 3).plain, '\u00B3');
      expect(inTextCitation(s, CitationStyle.ama, number: 12).plain, '\u00B9\u00B2');
    });
  });

  group('Vancouver', () {
    test('an article: the ICMJE shape, initials with no full stops', () {
      final s = _source(
        author: 'Halpern, S. D.; Ubel, P. A.; Caplan, A. L.',
        title: 'Solid organ transplantation in HIV infected patients',
        year: '2002',
        type: 'article',
        journal: 'N Engl J Med',
        volume: '347',
        issue: '4',
        pages: '284-287',
      );
      expect(
        referenceText(s, CitationStyle.vancouver, number: 1).plain,
        '1. Halpern SD, Ubel PA, Caplan AL. Solid organ transplantation in HIV '
        'infected patients. N Engl J Med. 2002;347(4):284\u20137.',
      );
    });

    test('seven authors list the first six, then et al', () {
      final s = _source(
        author: 'One, A.; Two, B.; Three, C.; Four, D.; Five, E.; Six, F.; '
            'Seven, G.',
        title: 'A long study',
        year: '2020',
        type: 'article',
        journal: 'N Engl J Med',
      );
      final text = referenceText(s, CitationStyle.vancouver, number: 4).plain;
      expect(
        text,
        startsWith('4. One A, Two B, Three C, Four D, Five E, Six F, et al. '),
      );
      expect(text.contains('Seven G'), isFalse);
    });

    test('a page range drops the repeated digits, a lettered one keeps both ends',
        () {
      final plain = _source(
        author: 'Smith, John',
        title: 'Retrieval practice',
        year: '2023',
        type: 'article',
        journal: 'N Engl J Med',
        pages: '6015-6026',
      );
      expect(
        referenceText(plain, CitationStyle.vancouver).plain,
        contains(':6015\u201326.'),
      );
      final lettered = _source(
        author: 'Smith, John',
        title: 'Retrieval practice',
        year: '2023',
        type: 'article',
        journal: 'N Engl J Med',
        pages: '331A-333A',
      );
      expect(
        referenceText(lettered, CitationStyle.vancouver).plain,
        contains(':331A\u2013333A.'),
      );
    });

    test('the in-text form is the number in brackets', () {
      final s = _source(author: 'Smith, John', title: 'Memory', year: '2021');
      expect(inTextCitation(s, CitationStyle.vancouver, number: 2).plain, '(2)');
    });
  });

  group('Turabian', () {
    test('a book: the year moves up behind the author', () {
      final s = _source(
        author: 'Kitamura, Katie',
        title: 'A Separation',
        year: '2017',
        place: 'New York',
        publisher: 'Riverhead Books',
      );
      expect(
        referenceText(s, CitationStyle.turabian).plain,
        'Kitamura, Katie. 2017. A Separation. New York: Riverhead Books.',
      );
    });

    test('two authors take an and, the second one the right way round', () {
      final s = _source(
        author: 'Sassler, Sharon; Miller, Amanda Jayne',
        title: 'Cohabitation Nation',
        year: '2017',
        place: 'Oakland',
        publisher: 'University of California Press',
      );
      expect(
        referenceText(s, CitationStyle.turabian).plain,
        'Sassler, Sharon, and Amanda Jayne Miller. 2017. Cohabitation Nation. '
        'Oakland: University of California Press.',
      );
    });

    test('a chapter is quoted, its book italic, its editors named', () {
      final s = _source(
        author: 'Rowlandson, Mary',
        title: 'The Narrative of My Captivity',
        year: '2016',
        type: 'chapter',
        journal: 'The Making of the American Essay',
        editors: "John D'Agata",
        pages: '19-56',
        place: 'Minneapolis',
        publisher: 'Graywolf Press',
      );
      expect(
        referenceText(s, CitationStyle.turabian).plain,
        'Rowlandson, Mary. 2016. "The Narrative of My Captivity." In The Making '
        "of the American Essay, edited by John D'Agata, 19\u201356. Minneapolis: "
        'Graywolf Press.',
      );
    });

    test('an article prints volume and issue after the journal', () {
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
        referenceText(s, CitationStyle.turabian).plain,
        'Smith, John. 2023. "Retrieval Practice." Journal of Learning 12 (3): '
        '45\u201352.',
      );
    });

    test('the in-text form is author, year, page, with no comma after the name',
        () {
      final s = _source(
          author: 'Kitamura, Katie', title: 'A Separation', year: '2017');
      expect(
        inTextCitation(s, CitationStyle.turabian, page: '25').plain,
        '(Kitamura 2017, 25)',
      );
      expect(
        inTextCitation(s, CitationStyle.turabian, page: '25', narrative: true)
            .plain,
        'Kitamura (2017, 25)',
      );
    });
  });

  group('the style list says what each one does', () {
    test('eight styles, each with a name and a note in both languages', () {
      expect(CitationStyle.values.length, 8);
      for (final style in CitationStyle.values) {
        expect(styleName(style).trim(), isNotEmpty);
        expect(styleNote(style, false).trim(), isNotEmpty);
        expect(styleNote(style, true).trim(), isNotEmpty);
      }
      expect(styleName(CitationStyle.ama), 'AMA 11');
      expect(styleName(CitationStyle.vancouver), 'Vancouver');
      expect(styleName(CitationStyle.turabian), 'Turabian 9');
    });
  });

  group('punctuation follows the script of the reference', () {
    test('an Arabic reference takes the Arabic comma and semicolon', () {
      final s = _source(
        author: 'سميث، جون',
        title: 'المراجع في البحث العربي',
        year: '2020',
        type: 'book',
        publisher: 'دار المعرفة',
        place: 'القاهرة',
      );
      final text = referenceText(s, CitationStyle.chicago).plain;
      expect(text, contains('\u060C'));
      expect(text.contains(','), isFalse, reason: text);
      expect(text.contains(';'), isFalse, reason: text);
    });

    test('a Latin reference keeps ASCII, even beside an Arabic title', () {
      final latin = _source(
        author: 'Smith, John',
        title: 'Memory and the classroom',
        year: '2021',
        publisher: 'Routledge',
        place: 'London',
      );
      final text = referenceText(latin, CitationStyle.chicago).plain;
      expect(text, contains(','));
      expect(text.contains('\u060C'), isFalse);

      final mixed = _source(
        author: 'Smith, John',
        title: 'المراجع في البحث العربي',
        year: '2021',
        publisher: 'Routledge',
      );
      final mixedText = referenceText(mixed, CitationStyle.chicago).plain;
      // A mark takes the script of the words on either side of it. The commas
      // inside "Smith, John." and "Routledge, 2021" are Latin field runs and
      // stay Latin; an Arabic word's own comma turns. One rule for the whole
      // line would put an Arabic comma inside a Latin name.
      expect(mixedText, contains('Smith, John.'));
      expect(mixedText, contains('Routledge, 2021.'));
    });

    test('an Arabic word keeps its comma beside a Latin field', () {
      final s = _source(
        author: 'سميث، جون',
        title: 'المراجع في البحث العربي',
        year: '2020',
        type: 'article',
        journal: 'مجلة البحث',
        volume: '12',
        issue: '3',
        pages: '45-67',
      );
      final apa = referenceText(s, CitationStyle.apa).plain;
      // The comma after the Arabic journal name turns; the commas inside the
      // volume and page run do not. The range carries its own isolate so the
      // paragraph's direction cannot lay 67 to the left of 45.
      expect(apa, contains('مجلة البحث\u060C 12(3), \u206645\u201367\u2069'),
          reason: apa);
      // IEEE is all Latin field labels, so none of its commas turn, and the
      // Arabic sentence that follows still gets its own.
      final ieee = referenceText(s, CitationStyle.ieee).plain;
      expect(ieee, contains('vol. 12, no. 3, pp. 45\u201367'), reason: ieee);
      expect(ieee, isNot(contains('12\u060C')), reason: ieee);
    });

    test('a page range keeps its written order in an Arabic reference', () {
      final s = _source(
        author: 'إدريس، س',
        title: 'المراجع في البحث العربي',
        year: '2024',
        type: 'article',
        journal: 'مجلة التعلم',
        volume: '12',
        issue: '3',
        pages: '45-67',
        doi: '10.1000/jl.2024.45',
      );
      final apa = referenceText(s, CitationStyle.apa).plain;
      // "45–67" is two numbers with a neutral between them: in an Arabic line the
      // second was laid to the left of the first and the range read backwards, in
      // the frame and in the pasted reference. The isolate holds the order.
      expect(apa, contains('\u206645\u201367\u2069'), reason: apa);
      // The DOI is one run and takes no isolates: a link with invisible
      // characters inside it is a link that does not open.
      expect(apa, contains('https://doi.org/10.1000/jl.2024.45'), reason: apa);
      expect(apa, isNot(contains('\u206610.1000')), reason: apa);
    });

    test('a DOI keeps its own punctuation', () {
      final s = _source(
        author: 'سميث، جون',
        title: 'المراجع في البحث العربي',
        year: '2020',
        type: 'article',
        journal: 'مجلة البحث',
        doi: '10.1000/abc',
      );
      final text = referenceText(s, CitationStyle.apa).plain;
      expect(text, contains('10.1000/abc'));
    });
  });

  group('a name typed with full stops', () {
    test('keeps the full stop that belongs to an initial', () {
      expect(parseName('Halpern, S. D.').invertedFull(), 'Halpern, S. D.');
      expect(parseName('Halpern, S. D.').naturalFull(), 'S. D. Halpern');
      expect(parseName('Smith, J.').invertedFull(), 'Smith, J.');
    });

    test('drops a full stop that closes the name itself', () {
      expect(parseName('Smith.').family, 'Smith');
      expect(parseName('Smith.').given, '');
    });

    test('a full-name style prints every initial with its stop', () {
      final s = _source(
        author: 'Halpern, S. D.; Ubel, P. A.; Caplan, A. L.',
        title: 'Solid organ transplantation',
        year: '2002',
        type: 'article',
        journal: 'Journal of Advanced Nursing',
        volume: '78',
        issue: '2',
        pages: '100-110',
      );
      expect(
        referenceText(s, CitationStyle.chicago).plain,
        startsWith('Halpern, S. D., P. A. Ubel, and A. L. Caplan.'),
      );
    });
  });

  group('a chapter names its editors', () {
    test('two editors take an ampersand and Eds.', () {
      final s = _source(
        author: 'Bjork, Robert A.',
        title: 'Memory and metamemory considerations',
        year: '1994',
        type: 'chapter',
        journal: 'Metacognition',
        editors: 'Janet Metcalfe; Arthur Shimamura',
        pages: '185-205',
        publisher: 'MIT Press',
      );
      expect(
        referenceText(s, CitationStyle.apa).plain,
        contains('In J. Metcalfe & A. Shimamura (Eds.), Metacognition'),
      );
    });

    test('one editor keeps the singular', () {
      final s = _source(
        author: 'Rowlandson, Mary',
        title: 'The narrative of my captivity',
        year: '2016',
        type: 'chapter',
        journal: 'The making of the American essay',
        editors: 'John D\'Agata',
        pages: '19-56',
        publisher: 'Graywolf Press',
      );
      expect(
        referenceText(s, CitationStyle.apa).plain,
        contains('In J. D\'Agata (Ed.), The making of the American essay'),
      );
    });
  });

  group('headline case, which Chicago and Turabian ask for', () {
    test('the small words stay down, the first and last come up', () {
      expect(
        headlineCase('the state of the art in the classroom'),
        'The State of the Art in the Classroom',
      );
    });

    test('the word after a colon is capitalised', () {
      expect(
        headlineCase('a study of learning: evidence from schools'),
        'A Study of Learning: Evidence from Schools',
      );
    });

    test('a preposition stays down however long it is', () {
      expect(
        headlineCase('assessment without levels: a guide for teachers'),
        'Assessment without Levels: A Guide for Teachers',
      );
    });

    test('a hyphenated compound is decided part by part', () {
      expect(
        headlineCase('self-report and follow-up'),
        'Self-Report and Follow-up',
      );
    });

    test('an acronym and a name with its own capitals are left alone', () {
      expect(
        headlineCase('HIV and AIDS in the classroom'),
        'HIV and AIDS in the Classroom',
      );
      expect(
        headlineCase('McDonald and the iPhone study'),
        'McDonald and the iPhone Study',
      );
    });

    test('Arabic and numbers pass through untouched', () {
      expect(headlineCase('المراجع في البحث'), 'المراجع في البحث');
      expect(headlineCase('3 ways to cite'), '3 Ways to Cite');
    });
  });

  group('AMA prints an article title in sentence case', () {
    test('a title-case article title is flagged, in both languages', () {
      final s = _source(
        author: 'Smith, John',
        title: 'Retrieval Practice in the Classroom',
        year: '2023',
        type: 'article',
        journal: 'Journal of Learning',
      );
      final warnings = citationWarnings(s, style: CitationStyle.ama);
      expect(warnings.any((w) => w.field == 'titlecase'), isTrue);
      expect(
        warnings.firstWhere((w) => w.field == 'titlecase').text(false),
        contains('sentence case'),
      );
      expect(
        warnings.firstWhere((w) => w.field == 'titlecase').text(true),
        contains('بحروف صغيرة'),
      );
    });

    test('a sentence-case article title is not flagged', () {
      final s = _source(
        author: 'Smith, John',
        title: 'Retrieval practice in the classroom',
        year: '2023',
        type: 'article',
        journal: 'Journal of Learning',
      );
      expect(
        citationWarnings(s, style: CitationStyle.ama)
            .any((w) => w.field == 'titlecase'),
        isFalse,
      );
    });

    test('a style that wants title case never shows the flag', () {
      final s = _source(
        author: 'Smith, John',
        title: 'Retrieval Practice in the Classroom',
        year: '2023',
        type: 'article',
        journal: 'Journal of Learning',
      );
      for (final style in [CitationStyle.mla, CitationStyle.chicago]) {
        expect(
          citationWarnings(s, style: style)
              .any((w) => w.field == 'titlecase'),
          isFalse,
          reason: '$style wants the capitals it was given',
        );
      }
    });

    test('APA carries its own version of the flag, with its own rule', () {
      final s = _source(
        author: 'Smith, John',
        title: 'Retrieval Practice in the Classroom',
        year: '2023',
        type: 'article',
        journal: 'Journal of Learning',
      );
      final apa = citationWarnings(s, style: CitationStyle.apa);
      expect(apa.any((w) => w.field == 'titlecase'), isTrue);
      expect(
        apa.firstWhere((w) => w.field == 'titlecase').text(false),
        contains('APA prints a title in sentence case'),
      );
      expect(
        apa.firstWhere((w) => w.field == 'titlecase').text(true),
        contains('APA تطبع العنوان'),
      );
    });
  });

  group('journal abbreviations, only where the NLM Catalog has one', () {
    test('AMA and Vancouver print the NLM abbreviation', () {
      final s = _source(
        author: 'Smith, John',
        title: 'Retrieval practice',
        year: '2023',
        type: 'article',
        journal: 'Journal of Advanced Nursing',
        volume: '78',
        issue: '2',
        pages: '100-110',
      );
      // AMA prints the page range as it is; Vancouver shortens it, which is
      // the one typographic rule the two numbered medical styles do not share.
      expect(
        referenceText(s, CitationStyle.ama).plain,
        contains('J Adv Nurs. 2023;78(2):100\u2013110.'),
      );
      expect(
        referenceText(s, CitationStyle.vancouver).plain,
        contains('J Adv Nurs. 2023;78(2):100\u201310.'),
      );
    });

    test('a journal the app does not know prints as it was typed', () {
      final s = _source(
        author: 'Smith, John',
        title: 'Retrieval practice',
        year: '2023',
        type: 'article',
        journal: 'Journal of Made Up Studies',
      );
      expect(
        referenceText(s, CitationStyle.vancouver).plain,
        contains('Journal of Made Up Studies. 2023.'),
      );
    });

    test('the name is found however the student writes it', () {
      expect(nlmAbbreviation('Journal of Advanced Nursing'), 'J Adv Nurs');
      expect(nlmAbbreviation('the journal of advanced nursing'), 'J Adv Nurs');
      expect(nlmAbbreviation('Journal of Advanced Nursing.'), 'J Adv Nurs');
      expect(nlmAbbreviation('Computers and Education'), 'Comput Educ');
      expect(nlmAbbreviation('Computers & Education'), 'Comput Educ');
      expect(nlmAbbreviation(''), isNull);
    });

    test('every row in the table is a real abbreviation under a clean key', () {
      expect(nlmAbbreviations.isNotEmpty, isTrue);
      for (final entry in nlmAbbreviations.entries) {
        expect(entry.value.trim(), isNotEmpty, reason: entry.key);
        expect(entry.key, nlmKey(entry.key), reason: entry.key);
      }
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

    test('a numbered style keeps the order the sources were added', () {
      expect(bibliographyOrder(sources, CitationStyle.ieee), [0, 1, 2, 3]);
      expect(bibliographyOrder(sources, CitationStyle.ama), [0, 1, 2, 3]);
      expect(bibliographyOrder(sources, CitationStyle.vancouver), [0, 1, 2, 3]);
    });

    test('AMA and Vancouver number their list, Turabian does not', () {
      final ama = bibliographyText(sources, CitationStyle.ama).split('\n\n');
      expect(ama.first, startsWith('1. '));
      expect(ama.last, startsWith('4. '));
      final van =
          bibliographyText(sources, CitationStyle.vancouver).split('\n\n');
      expect(van.first, startsWith('1. '));
      final tur = bibliographyText(sources, CitationStyle.turabian);
      // Turabian's year is not a list number, so no entry opens with one.
      for (final entry in tur.split('\n\n')) {
        expect(entry, isNot(matches(RegExp(r'^\d+\. '))));
      }
      expect(
        tur.split('\n\n').first,
        startsWith('Assessment without levels. 2019.'),
      );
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

  // The shape of the crash the store-art capture found: any word with no Latin
  // letter in it. Every word of an Arabic title is one, and so is a bare year in
  // an English title, which is why this was not an Arabic-only bug.
  test('a word with no Latin letters is not title case, and does not throw', () {
    for (final title in [
      'المراجع في البحث العربي',
      'المراجع',
      'المراجع، في البحث',
      '2023',
      '(2023)',
      'Smith 2023',
      'المراجع 2023 Smith',
    ]) {
      expect(() => looksTitleCased(title), returnsNormally, reason: title);
    }
    expect(looksTitleCased('المراجع في البحث العربي'), isFalse);
    expect(looksTitleCased('المراجع'), isFalse);
    expect(looksTitleCased('2023'), isFalse);
    // A bare year is not a capitalised word, so a title that holds one and
    // nothing else in capitals is not title case.
    expect(looksTitleCased('Smith 2023'), isFalse);
    expect(looksTitleCased('Memory and the Classroom'), isTrue);
  });

  test('a title in Arabic is left exactly as it was typed', () {
    expect(headlineCase('المراجع في البحث العربي'), 'المراجع في البحث العربي');
    expect(headlineCase('المراجع، في البحث'), 'المراجع، في البحث');
    expect(headlineCase('2023'), '2023');
    expect(headlineCase('(2023)'), '(2023)');
    expect(headlineCase('Smith 2023'), 'Smith 2023');
  });

  // The Arabic build transliterates its authors, so the word that joins them is
  // Arabic too: one citation is one language. «و» attaches to the name it
  // introduces, so it carries no space after it and no comma of its own before
  // a pair.
  group('the word between two authors follows the script of the names', () {
    final arabic = _source(
      author: 'إدريس, س.; رحمن, أ.',
      title: 'المراجع في البحث العربي',
      year: '2024',
    );
    final arabicThree = _source(
      author: 'إدريس, س.; رحمن, أ.; سميث, ج.',
      title: 'المراجع في البحث العربي',
      year: '2024',
    );
    final latin = _source(
      author: 'Idris, S.; Rahman, A.',
      title: 'References in Arabic research',
      year: '2024',
    );

    test('two Arabic authors join with «و», in the text and in the list', () {
      final narrative =
          inTextCitation(arabic, CitationStyle.apa, narrative: true).plain;
      final bracketed = inTextCitation(arabic, CitationStyle.apa).plain;
      final list = referenceText(arabic, CitationStyle.apa).plain;
      expect(narrative, startsWith('إدريس ورحمن'));
      expect(narrative, isNot(contains('and')));
      expect(bracketed, '(إدريس ورحمن، 2024)');
      expect(list, isNot(contains('&')));
      expect(list, isNot(contains('and')));
      expect(list, contains('ورحمن'));
    });

    test('three Arabic authors keep the comma and put «و» on the last', () {
      final list = referenceText(arabicThree, CitationStyle.apa).plain;
      final harvard = referenceText(arabicThree, CitationStyle.harvard).plain;
      // APA prints the serial comma, so the last name is introduced by «، و»;
      // Harvard does not, and keeps its own shape with « و».
      expect(list, contains('، وسميث'));
      for (final text in [list, harvard]) {
        expect(text, isNot(contains('and')));
        expect(text, isNot(contains('&')));
        expect(text, contains('وسميث'));
      }
    });

    test('Latin names keep the words APA asks for', () {
      expect(
        inTextCitation(latin, CitationStyle.apa, narrative: true).plain,
        'Idris and Rahman (2024)',
      );
      expect(inTextCitation(latin, CitationStyle.apa).plain, '(Idris & Rahman, 2024)');
      expect(
        referenceText(latin, CitationStyle.apa).plain,
        startsWith('Idris, S., & Rahman, A. (2024).'),
      );
    });
  });
}
