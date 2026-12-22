/// The eight styles, done properly.
///
/// A citation app is only worth what its formatter is worth: a string joined
/// with commas looks like a reference and fails a marker. This file holds the
/// rules that actually decide a reference - how a name is inverted, where the
/// year sits, which part is italic, when "et al." starts, what replaces a
/// missing author or year - and returns the reference as spans so the screen can
/// italicise the title rather than describe it.
///
/// Pure Dart on purpose: no Flutter import, so every rule here is testable
/// without a widget.
library;

import 'nlm.dart';

/// The four source types a student cites, plus the two that trip them up.
enum SourceKind { book, chapter, article, web, report, thesis }

SourceKind sourceKindFrom(String raw) {
  switch (raw.trim().toLowerCase()) {
    case 'article':
    case 'journal':
    case 'journalarticle':
      return SourceKind.article;
    case 'chapter':
      return SourceKind.chapter;
    case 'web':
    case 'website':
    case 'webpage':
      return SourceKind.web;
    case 'report':
      return SourceKind.report;
    case 'thesis':
    case 'dissertation':
      return SourceKind.thesis;
    default:
      return SourceKind.book;
  }
}

/// One name, split the way every style needs it: family name for sorting and
/// for the inverted form, given name for the initials.
class PersonName {
  const PersonName({required this.family, this.given = ''});

  final String family;
  final String given;

  bool get isEmpty => family.isEmpty && given.isEmpty;

  /// "J. K." from "John K." or from "J.K." or from "J. K.".
  String initials() {
    final cleaned = given.replaceAll(RegExp(r'[.]'), ' ').trim();
    if (cleaned.isEmpty) return '';
    final parts = cleaned.split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    return parts.map((p) => '${p[0].toUpperCase()}.').join(' ');
  }

  /// "John K." kept as written, for the styles that print the full given name.
  String get givenFull => given.trim();

  /// "Family, J. K." - the inverted form APA, Harvard and Chicago want.
  String inverted() {
    final i = initials();
    return i.isEmpty ? family : '$family, $i';
  }

  /// "J. K. Family" - the natural order IEEE and Chicago notes want.
  String natural() {
    final i = initials();
    return i.isEmpty ? family : '$i $family';
  }

  /// "Family, John K." - MLA and Chicago bibliography want the full name.
  String invertedFull() =>
      givenFull.isEmpty ? family : '$family, $givenFull';

  /// "John K. Family" - the form a Chicago note prints.
  String naturalFull() =>
      givenFull.isEmpty ? family : '$givenFull $family';

  String sortKey() => family.toLowerCase().trim();
}

/// A source as the formatter sees it: names parsed, fields resolved, nothing
/// invented. A field the user did not give stays empty and each style decides
/// what to do about that (drop it, or print n.d.).
class CitationSource {
  CitationSource({
    required this.authors,
    required this.editors,
    required this.title,
    required this.year,
    required this.kind,
    required this.container,
    required this.publisher,
    required this.place,
    required this.volume,
    required this.issue,
    required this.pages,
    required this.doi,
    required this.url,
    required this.accessed,
    required this.edition,
  });

  final List<PersonName> authors;
  final String editors;
  final String title;
  final String year;
  final SourceKind kind;

  /// The journal for an article, the book title for a chapter, the site name
  /// for a web page.
  final String container;
  final String publisher;
  final String place;
  final String volume;
  final String issue;
  final String pages;
  final String doi;
  final String url;

  /// The date the user read the page, as yyyy-mm-dd.
  final String accessed;
  final String edition;

  /// The same source with a different year, used to carry the a/b letter that
  /// tells two works by one author in one year apart. Nothing else changes.
  CitationSource withYear(String newYear) => CitationSource(
        authors: authors,
        editors: editors,
        title: title,
        year: newYear,
        kind: kind,
        container: container,
        publisher: publisher,
        place: place,
        volume: volume,
        issue: issue,
        pages: pages,
        doi: doi,
        url: url,
        accessed: accessed,
        edition: edition,
      );

  factory CitationSource.fromRecord(Map<String, dynamic> r) {
    String t(String k) => '${r[k] ?? ''}'.trim();
    final kind = sourceKindFrom(t('type'));
    final publisher = t('publisher');
    return CitationSource(
      authors: parseNames(t('author')),
      editors: t('editors'),
      title: t('title'),
      // A year is a number in the editor; an empty one is "no date", not zero.
      year: t('year'),
      kind: kind,
      container: switch (kind) {
        SourceKind.article => t('journal').isEmpty ? publisher : t('journal'),
        SourceKind.chapter => t('journal').isEmpty ? publisher : t('journal'),
        SourceKind.web => t('journal').isEmpty ? publisher : t('journal'),
        _ => '',
      },
      publisher: publisher,
      place: t('place'),
      volume: t('volume'),
      issue: t('issue'),
      pages: normalisePages(t('pages')),
      doi: normaliseDoi(t('doi')),
      url: t('url'),
      accessed: t('accessed'),
      edition: t('edition'),
    );
  }

  bool get hasYear => year.isNotEmpty && year != '0';
  bool get hasAuthor => authors.isNotEmpty;
  bool get isArticle => kind == SourceKind.article;
  bool get isChapter => kind == SourceKind.chapter;
  bool get isWeb => kind == SourceKind.web;

  /// What goes where the author would go when there is no author: the title.
  String get titleForAuthorSlot => title;

  /// The link a reference ends with: the DOI if there is one, because a DOI is
  /// permanent and a URL is not.
  String get link {
    if (doi.isNotEmpty) return doi;
    return url;
  }

  String get accessDate => formatDay(accessed, long: true);
}

/// Splits a name list written any of the ways people actually write one:
/// "Smith, J.; Jones, K.", "Smith, J. and Jones, K.", "John Smith, Karen
/// Jones", and the Arabic comma. Every part is then read as either
/// "Family, Given" or "Given Family".
List<PersonName> parseNames(String raw) {
  final text = raw.trim();
  if (text.isEmpty) return const [];
  var parts = <String>[];
  if (text.contains(';')) {
    parts = text.split(';');
  } else if (RegExp(r'\s+and\s+', caseSensitive: false).hasMatch(text)) {
    parts = text.split(RegExp(r'\s+and\s+', caseSensitive: false));
  } else if (text.contains('&')) {
    parts = text.split('&');
  } else {
    // No separator: one name, unless it is written "Family, Given, Family,
    // Given" with an even number of commas, which reads as two people.
    final commas = ','.allMatches(text).length;
    if (commas >= 2 && commas.isEven) {
      final chunks = text.split(',');
      final merged = <String>[];
      for (var i = 0; i < chunks.length; i += 2) {
        merged.add('${chunks[i]},${i + 1 < chunks.length ? chunks[i + 1] : ''}');
      }
      parts = merged;
    } else {
      parts = [text];
    }
  }
  final names = <PersonName>[];
  for (final part in parts) {
    final one = parseName(part);
    if (!one.isEmpty) names.add(one);
  }
  return names;
}

/// Words that mark a name as an organisation rather than a person. An
/// organisation is printed whole and never inverted: "Department for Education"
/// came out as "for Education, Department" in every style before this.
const Set<String> _corporateWords = {
  'department', 'ministry', 'organisation', 'organization', 'council',
  'association', 'university', 'institute', 'institution', 'committee',
  'agency', 'office', 'commission', 'society', 'federation', 'union', 'bank',
  'group', 'foundation', 'centre', 'center', 'authority', 'board', 'bureau',
  'service', 'services', 'statistics', 'oecd', 'unesco', 'unicef', 'world',
  'national', 'federal', 'government', 'parliament', 'college', 'school',
};

PersonName parseName(String raw) {
  var text = raw.trim().replaceAll(RegExp(r'\s+'), ' ');
  final orgWords = text.toLowerCase().split(' ');
  if (!text.contains(',') &&
      text.contains(' ') &&
      orgWords.any(_corporateWords.contains)) {
    return PersonName(family: text);
  }
  if (text.isEmpty) return const PersonName(family: '');
  // A full stop that closes the whole name belongs to the name, not to an
  // initial: "Smith." is Smith, and "Smith, J." is Smith with the initial J.
  // Stripping both was costing the period of an initial, so a name typed
  // "Halpern, S. D." printed as "Halpern, S. D," in every full-name style.
  if (!RegExp(r'(^|\s)[A-Za-z]\.$').hasMatch(text)) {
    text = text.replaceAll(RegExp(r'\.$'), '').trim();
  }
  final comma = text.indexOf(',');
  final arabicComma = text.indexOf('\u060C');
  final splitAt = comma >= 0 ? comma : arabicComma;
  if (splitAt >= 0) {
    final family = text.substring(0, splitAt).trim();
    final given = text.substring(splitAt + 1).trim();
    return PersonName(family: family, given: given);
  }
  final words = text.split(' ').where((w) => w.isNotEmpty).toList();
  if (words.length == 1) return PersonName(family: words.first);
  // "Given Family": the last word is the family name. "van der Berg" keeps the
  // particle with the family name because the last two words are lowercase.
  var familyStart = words.length - 1;
  while (familyStart > 1 &&
      words[familyStart - 1].isNotEmpty &&
      words[familyStart - 1][0] == words[familyStart - 1][0].toLowerCase()) {
    familyStart -= 1;
  }
  return PersonName(
    family: words.sublist(familyStart).join(' '),
    given: words.sublist(0, familyStart).join(' '),
  );
}

/// "45-52", "45–52" and "45 - 52" all become "45–52": the en dash is what every
/// style prints, and a hyphen is what everyone types.
String normalisePages(String raw) {
  final text = raw.trim();
  if (text.isEmpty) return '';
  return text.replaceAll(RegExp(r'\s*[-–—]\s*'), '\u2013');
}

/// A DOI pasted as a URL, as "doi:10...", or bare all become the https form
/// APA and MLA print.
String normaliseDoi(String raw) {
  var text = raw.trim();
  if (text.isEmpty) return '';
  text = text.replaceFirst(RegExp(r'^https?://(dx\.)?doi\.org/', caseSensitive: false), '');
  text = text.replaceFirst(RegExp(r'^doi:\s*', caseSensitive: false), '');
  if (text.isEmpty) return '';
  return 'https://doi.org/$text';
}

const _monthsLong = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

const _monthsShort = [
  'Jan.',
  'Feb.',
  'Mar.',
  'Apr.',
  'May',
  'June',
  'July',
  'Aug.',
  'Sept.',
  'Oct.',
  'Nov.',
  'Dec.',
];

/// A stored date (yyyy-mm-dd) as a style prints it. Empty stays empty: a date
/// the user did not give is not a date we make up.
String formatDay(String iso, {bool long = false, bool short = false}) {
  final raw = iso.trim();
  if (raw.isEmpty) return '';
  final date = DateTime.tryParse(raw);
  if (date == null) return raw;
  final month = long
      ? _monthsLong[date.month - 1]
      : short
          ? _monthsShort[date.month - 1]
          : '${date.month}';
  if (long) return '$month ${date.day}, ${date.year}';
  if (short) return '$month ${date.day}, ${date.year}';
  return '$month ${date.day}, ${date.year}';
}

/// "2" becomes "2nd ed.", "2nd" stays "2nd ed.".
String editionLabel(String raw) {
  final text = raw.trim();
  if (text.isEmpty) return '';
  if (RegExp(r'ed\.?$', caseSensitive: false).hasMatch(text)) {
    return text.replaceFirst(RegExp(r'ed\.?$', caseSensitive: false), 'ed.');
  }
  final match = RegExp(r'^(\d+)').firstMatch(text);
  if (match != null) {
    final n = int.tryParse(match.group(1)!) ?? 0;
    final suffix = switch (n % 100) {
      11 || 12 || 13 => 'th',
      _ => switch (n % 10) {
          1 => 'st',
          2 => 'nd',
          3 => 'rd',
          _ => 'th',
        },
      };
    return '$n$suffix ed.';
  }
  return text;
}

/// A piece of a reference that is or is not italic, so the screen can print the
/// title of a whole work in italics and the title of an article in roman.
class RefSpan {
  const RefSpan(this.text, {this.italic = false});
  final String text;
  final bool italic;
}

class Ref {
  const Ref(this.spans);
  final List<RefSpan> spans;

  String get plain => spans.map((s) => s.text).join();

  static Ref of(String text) => Ref([RefSpan(text)]);
  static Ref italic(String text) => Ref([RefSpan(text, italic: true)]);

  @override
  String toString() => plain;
}

/// Builds a reference as a list of spans. Punctuation lives here, in one place,
/// so a period after an italic title is never inside the italics by accident.
class _Builder {
  final List<RefSpan> _spans = [];
  final List<String> _plain = [];

  void add(String text, {bool italic = false}) {
    if (text.isEmpty) return;
    _plain.add(text);
    _spans.add(RefSpan(text, italic: italic));
  }

  /// Adds text with a full stop, unless it already ends with terminal
  /// punctuation - "Routledge." must not become "Routledge..".
  void addStopped(String text, {bool italic = false}) {
    if (text.isEmpty) return;
    final endsStopped = RegExp(r'[.!?]$').hasMatch(text);
    add(endsStopped ? text : '$text.', italic: italic);
  }

  void space() => add(' ');

  bool get isEmpty => _plain.isEmpty;

  Ref build() => Ref(List.unmodifiable(_spans));

  @override
  String toString() => _plain.join();
}

/// The eight styles, in the order the app offers them.
enum CitationStyle {
  apa,
  mla,
  harvard,
  chicago,
  ieee,
  ama,
  vancouver,
  turabian,
}

/// The name a style is shown under, and the edition the app implements.
///
/// A number in a name is a promise: it tells the reader which edition's rules
/// they are getting, so a style that has a numbered edition in common use
/// carries it and a style that does not stays bare. The five that carry one:
///
///   APA 7        Publication Manual, 7th edition (2020)
///   MLA 9        MLA Handbook, 9th edition (2021)
///   AMA 11       AMA Manual of Style, 11th edition (2020)
///   Chicago 17   The Chicago Manual of Style, 17th edition (2017)
///   Turabian 9   A Manual for Writers, 9th edition (2018)
///
/// Harvard, IEEE and Vancouver are cited without a numbered edition, so their
/// names carry none. A new edition is a one-line edit here, and the line above
/// it is where its year goes.
const citationStyleNames = <CitationStyle, String>{
  CitationStyle.apa: 'APA 7',
  CitationStyle.mla: 'MLA 9',
  CitationStyle.harvard: 'Harvard',
  CitationStyle.chicago: 'Chicago 17',
  CitationStyle.ieee: 'IEEE',
  CitationStyle.ama: 'AMA 11',
  CitationStyle.vancouver: 'Vancouver',
  CitationStyle.turabian: 'Turabian 9',
};

const citationStyleNotes = <CitationStyle, String>{
  CitationStyle.apa: 'Author, year, title. In-text (Smith, 2021)',
  CitationStyle.mla: 'Author, title, container. In-text (Smith 45)',
  CitationStyle.harvard: 'Author, year, title. In-text (Smith, 2021, p. 45)',
  CitationStyle.chicago: 'Notes and bibliography. In-text a note number',
  CitationStyle.ieee: 'Numbered by first citation. In-text [1]',
  CitationStyle.ama: 'Numbered by first citation. In-text a superscript number',
  CitationStyle.vancouver: 'Numbered by first citation. In-text (1)',
  CitationStyle.turabian: 'Author, year, title. In-text (Smith 2021, 45)',
};

/// The one-line rule under the chips, in the reader's language. An English
/// rule printed on an Arabic page is the mixing the store rules forbid, so the
/// notes are localised rather than left as English.
const citationStyleNotesAr = <CitationStyle, String>{
  CitationStyle.apa: 'المؤلف والسنة والعنوان. في المتن (سميث، 2021)',
  CitationStyle.mla: 'المؤلف والعنوان والحاوية. في المتن (سميث 45)',
  CitationStyle.harvard: 'المؤلف والسنة والعنوان. في المتن (سميث، 2021، ص. 45)',
  CitationStyle.chicago: 'حواشٍ وببليوغرافيا. في المتن رقم الحاشية',
  CitationStyle.ieee: 'مرقّم بترتيب أول استشهاد. في المتن [1]',
  CitationStyle.ama: 'مرقّم بترتيب أول استشهاد. في المتن رقم مرتفع',
  CitationStyle.vancouver: 'مرقّم بترتيب أول استشهاد. في المتن (1)',
  CitationStyle.turabian: 'المؤلف والسنة والعنوان. في المتن (سميث 2021، 45)',
};

String styleName(CitationStyle s) => citationStyleNames[s]!;
String styleNote(CitationStyle s, bool arabic) =>
    (arabic ? citationStyleNotesAr : citationStyleNotes)[s]!;

// ---------------------------------------------------------------------------
// Names, per style
// ---------------------------------------------------------------------------

/// The word that introduces the last name in a list, in the script those names
/// are written in. The Arabic build transliterates its authors, so an Arabic
/// list takes «و», which attaches to the name it introduces and carries no
/// space of its own: «إدريس، ورحمن». A Latin list keeps the style's own word,
/// "and " in a sentence and "& " in a reference list.
///
/// The choice follows the names rather than a locale, so one citation stays one
/// language: a source typed in Latin letters keeps its Latin connector even
/// inside the Arabic build.
String _lastJoin(List<String> names, {String latin = 'and '}) =>
    names.any(_isArabic) ? 'و' : latin;

/// APA 7: up to twenty names, "&" before the last one, initials.
String _apaNames(List<PersonName> names) {
  if (names.isEmpty) return '';
  final inverted = names.map((n) => n.inverted()).toList();
  if (inverted.length == 1) return inverted.first;
  final amp = _lastJoin(inverted, latin: '& ');
  if (inverted.length == 2) return '${inverted[0]}, $amp${inverted[1]}';
  if (inverted.length <= 20) {
    final head = inverted.sublist(0, inverted.length - 1).join(', ');
    return '$head, $amp${inverted.last}';
  }
  final head = inverted.take(19).join(', ');
  return '$head, . . . ${inverted.last}';
}

/// MLA 9: one name inverted; two names joined with "and"; three or more become
/// the first name plus "et al.".
String _mlaNames(List<PersonName> names) {
  if (names.isEmpty) return '';
  if (names.length == 1) return names.first.invertedFull();
  if (names.length == 2) {
    final a = names[0].invertedFull();
    final b = names[1].naturalFull();
    return '$a, ${_lastJoin([a, b])}$b';
  }
  return '${names.first.invertedFull()}, et al.';
}

/// Harvard (Cite Them Right): initials, "and" before the last, et al. from four.
String _harvardNames(List<PersonName> names) {
  if (names.isEmpty) return '';
  final inverted = names.map((n) => n.inverted()).toList();
  if (inverted.length == 1) return inverted.first;
  final and = _lastJoin(inverted);
  if (inverted.length == 2) return '${inverted[0]} $and${inverted[1]}';
  if (inverted.length == 3) {
    return '${inverted[0]}, ${inverted[1]} $and${inverted[2]}';
  }
  return '${inverted.first} et al.';
}

/// Chicago 17 bibliography: up to ten names, the first inverted, "and" before
/// the last; more than ten becomes the first seven plus "et al.".
String _chicagoNames(List<PersonName> names) {
  if (names.isEmpty) return '';
  final first = names.first.invertedFull();
  if (names.length == 1) return first;
  final rest = names.sublist(1).map((n) => n.naturalFull()).toList();
  final and = _lastJoin(rest);
  if (names.length == 2) return '$first, $and${rest.first}';
  if (names.length <= 10) {
    return '$first, ${rest.sublist(0, rest.length - 1).join(', ')}, $and${rest.last}';
  }
  final head = rest.take(6).join(', ');
  return '$first, $head, et al.';
}

/// IEEE: initials then family, "and" before the last, et al. from three.
String _ieeeNames(List<PersonName> names) {
  if (names.isEmpty) return '';
  final natural = names.map((n) => n.natural()).toList();
  if (natural.length == 1) return natural.first;
  if (natural.length == 2) {
    return '${natural[0]} ${_lastJoin(natural)}${natural[1]}';
  }
  return '${natural.first} et al.';
}

// ---------------------------------------------------------------------------
// References
// ---------------------------------------------------------------------------

/// The words Chicago keeps lowercase in a headline unless they carry the
/// emphasis: articles, the coordinating conjunctions, and every preposition,
/// however long. "Off", "via" and "versus" are as lowercase as "of".
const Set<String> _headlineSmall = {
  'a', 'an', 'the',
  'and', 'but', 'for', 'nor', 'or', 'so', 'yet',
  'about', 'above', 'across', 'after', 'against', 'along', 'amid', 'among',
  'around', 'as', 'at', 'before', 'behind', 'below', 'beneath', 'beside',
  'besides', 'between', 'beyond', 'by', 'despite', 'down', 'during', 'except',
  'from', 'in', 'inside', 'into', 'like', 'near', 'of', 'off', 'on', 'onto',
  'out', 'outside', 'over', 'past', 'per', 'since', 'than', 'through',
  'throughout', 'till', 'to', 'toward', 'towards', 'under', 'underneath',
  'unless', 'unlike', 'until', 'up', 'upon', 'versus', 'via', 'with',
  'within', 'without',
};

bool _hasLatin(String w) => RegExp(r'[A-Za-z]').hasMatch(w);

String _lead(String w) => RegExp(r'^[^A-Za-z]*').firstMatch(w)!.group(0)!;
String _trail(String w) => RegExp(r'[^A-Za-z]*$').firstMatch(w)!.group(0)!;

/// The Latin part of a word, with the punctuation around it removed.
///
/// Total on purpose: a word with no Latin letter in it - every word of an
/// Arabic title, a bare year, a bracketed number - is all lead and all trail, so
/// the two cut points meet and cross. Cutting the string there threw RangeError
/// and took the reference preview down with it. A word that has no Latin core
/// has an empty core, and every caller already handles empty.
String _core(String w) {
  if (!_hasLatin(w)) return '';
  final start = _lead(w).length;
  final end = w.length - _trail(w).length;
  return start < end ? w.substring(start, end) : '';
}

/// A word that already carries its own capitals - an acronym, a name like
/// McDonald, a product like iPhone - is left exactly as it was typed. A
/// capitalising rule that "fixes" HIV into Hiv has broken the reference.
bool _fixedCaps(String core) {
  if (core.isEmpty) return false;
  if (RegExp(r'[A-Z]').hasMatch(core.substring(1))) return true;
  return core.length > 1 && core == core.toUpperCase();
}

String _raise(String w) {
  final core = _core(w);
  if (core.isEmpty) return w;
  return '${_lead(w)}${core[0].toUpperCase()}${core.substring(1).toLowerCase()}'
      '${_trail(w)}';
}

String _drop(String w) {
  final core = _core(w);
  if (core.isEmpty) return w;
  return '${_lead(w)}${core.toLowerCase()}${_trail(w)}';
}

/// One part of a hyphenated compound. [edge] is true for the first and last
/// words of the title, which keep their capital whatever they are.
String _hyphenPart(String part, {required bool edge, required bool afterBreak}) {
  if (!_hasLatin(part)) return part;
  if (_fixedCaps(_core(part))) return part;
  final core = _core(part).toLowerCase();
  if (!edge && !afterBreak && _headlineSmall.contains(core)) return _drop(part);
  return _raise(part);
}

/// Chicago and Turabian headline style, and AMA's title case for a whole work.
///
/// The first and last words are always capitalised, so is the first word after
/// a colon or a full stop, and the small words above stay down everywhere else.
/// A hyphenated compound is decided part by part, which is why "Follow-Up" comes
/// out as "Follow-up": "up" is a preposition. Arabic, numbers and acronyms pass
/// through untouched.
String headlineCase(String raw) {
  final text = raw.trim();
  if (text.isEmpty) return text;
  final words = text.split(' ');
  final out = <String>[];
  for (var i = 0; i < words.length; i++) {
    final w = words[i];
    if (!_hasLatin(w)) {
      out.add(w);
      continue;
    }
    final edge = i == 0 || i == words.length - 1;
    final afterBreak =
        i > 0 && RegExp(r'[:.?!]["\u201D\u2019]?$').hasMatch(words[i - 1]);
    if (w.contains('-')) {
      final parts = w.split('-');
      final rebuilt = <String>[];
      for (var j = 0; j < parts.length; j++) {
        // Only the first part of a compound can be the title's first word.
        // The parts after it are decided by the small-word list alone, which is
        // why the last word of a title prints "State-of-the-Art" but
        // "Follow-up": "art" is a noun and "up" is a preposition.
        rebuilt.add(_hyphenPart(
          parts[j],
          edge: edge && j == 0,
          afterBreak: afterBreak,
        ));
      }
      out.add(rebuilt.join('-'));
      continue;
    }
    if (_fixedCaps(_core(w))) {
      out.add(w);
      continue;
    }
    if (!edge && !afterBreak && _headlineSmall.contains(_core(w).toLowerCase())) {
      out.add(_drop(w));
    } else {
      out.add(_raise(w));
    }
  }
  return out.join(' ');
}

/// True when a title is written in title case, which is what an AMA article
/// title must not be. The check is deliberately generous: a false alarm costs a
/// glance, a missed one ships a reference the marker will circle.
bool looksTitleCased(String raw) {
  final words = raw.trim().split(' ');
  if (words.length < 2) return false;
  for (var i = 1; i < words.length; i++) {
    // Asked before the word is cut up: a word with no Latin letter has nothing
    // for the title-case check to look at, and it is the common case in an
    // Arabic paper.
    if (!_hasLatin(words[i])) continue;
    final core = _core(words[i]);
    if (core.isEmpty) continue;
    if (_fixedCaps(core)) continue;
    if (_headlineSmall.contains(core.toLowerCase())) continue;
    if (RegExp(r'^[A-Z]').hasMatch(core)) return true;
  }
  return false;
}

/// The digits of a number as superscript characters, for AMA's in-text form.
/// A plain text field cannot carry a raised style, so the characters
/// themselves are raised and stay raised wherever the sentence is pasted.
String superscriptNumber(int number) {
  const map = {
    '0': '\u2070',
    '1': '\u00B9',
    '2': '\u00B2',
    '3': '\u00B3',
    '4': '\u2074',
    '5': '\u2075',
    '6': '\u2076',
    '7': '\u2077',
    '8': '\u2078',
    '9': '\u2079',
  };
  return '$number'.split('').map((c) => map[c] ?? c).join();
}

/// Punctuation follows the script of the text it sits in, and the reference is
/// the unit: a reference written in Arabic takes the Arabic comma, semicolon and
/// question mark throughout, and a reference written in Latin keeps ASCII. It is
/// never half of each, because a reference that switches script mid-line reads
/// as a translation that gave up.
///
/// Colons are left alone: a URL and a DOI carry them, and an Arabic colon inside
/// a link would break the link.
/// Whether the nearest non-space character on one side of a mark is Arabic.
bool _arabicNeighbour(List<String> chars, int from, int step) {
  for (var i = from + step; i >= 0 && i < chars.length; i += step) {
    if (chars[i].trim().isEmpty) continue;
    return _isArabic(chars[i]);
  }
  return false;
}

/// A comma, semicolon or question mark takes the script of the words around it.
/// An Arabic sentence gets the Arabic mark, and a run of Latin field labels
/// keeps its own: "vol. 12, no. 3, pp. 45-67" is one Latin sequence inside an
/// Arabic reference, and an Arabic comma in the middle of it belongs to neither
/// language. A mark with Arabic on either side turns, which is what carries the
/// comma after an Arabic word into a Latin volume number.
String _toArabicPunctuation(String text) {
  const arabic = {',': '\u060C', ';': '\u061B', '?': '\u061F'};
  final chars = text.split('');
  for (var i = 0; i < chars.length; i++) {
    final mark = arabic[chars[i]];
    if (mark == null) continue;
    if (_arabicNeighbour(chars, i, -1) || _arabicNeighbour(chars, i, 1)) {
      chars[i] = mark;
    }
  }
  return chars.join();
}

bool _isArabic(String text) => RegExp(r'[\u0600-\u06FF]').hasMatch(text);

/// A page range in an Arabic reference: "45–67" is two numbers with a neutral
/// between them, and a neutral between two numbers takes the paragraph's own
/// direction, so in an Arabic line the second number is laid to the left of the
/// first and the range reads "67–45" - in the frame and in whatever the user
/// pastes. One isolate keeps the range in the order it was written.
///
/// The range is left alone when the text it sits in is a Latin run: "pp. 45–67"
/// inside IEEE's Latin field labels is surrounded by letters, the neutral takes
/// their direction, and the range already prints in order - an isolate there
/// would put invisible characters inside a Latin sequence for nothing. Only the
/// dash-joined pair is touched, so a DOI in the same reference is copied clean.
final RegExp _pageRange = RegExp('\\d+[\u2013\u2014]\\d+');

String _bidiRanges(String full, int from, int to) => full
    .substring(from, to)
    .replaceAllMapped(
      _pageRange,
      (m) {
        // The neighbour is read from the whole reference, not from the span:
        // the character before a range can sit in the span before it.
        final before = _strongBefore(full, from + m.start!);
        final isolate = before.isEmpty ||
            _isArabic(before) ||
            RegExp(r'\d').hasMatch(before);
        return isolate ? '\u2066${m[0]}\u2069' : m[0]!;
      },
    );

/// The nearest letter or digit to the left, skipping the spaces and the marks
/// between. A digit counts as right-to-left here because that is how the bidi
/// algorithm weighs it against a neutral.
String _strongBefore(String text, int index) {
  for (var i = index - 1; i >= 0; i--) {
    final ch = text[i];
    if (RegExp(r'[\s.,;:\-–—()\[\]/"\u060C\u061B\u061F]').hasMatch(ch)) {
      continue;
    }
    return ch;
  }
  return '';
}

/// The decision is made once, on the whole reference, and then applied to every
/// span of it. Deciding per span was the first attempt and it split a reference
/// down the middle: the author's comma stayed ASCII while the Arabic title's
/// comma turned, which is the half-translated line this rule exists to prevent.
Ref _inScript(Ref r) {
  if (!_isArabic(r.plain)) return r;
  // The marks are decided on the whole line and then cut back into the spans:
  // a comma at the edge of an italic title still has to see the Arabic word on
  // the other side of the span boundary.
  final marked = _toArabicPunctuation(r.plain);
  final spans = <RefSpan>[];
  var offset = 0;
  for (final span in r.spans) {
    final end = offset + span.text.length;
    // The isolates go in after the cut, because they add characters and the
    // offsets above are the ones the cut needs.
    spans.add(RefSpan(_bidiRanges(marked, offset, end), italic: span.italic));
    offset = end;
  }
  return Ref(spans);
}

/// One reference in one style. [number] is the IEEE number, ignored elsewhere.
Ref referenceText(
  CitationSource s,
  CitationStyle style, {
  int number = 1,
  String letter = '',
}) {
  return _inScript(
    _referenceText(_withLetter(s, letter), style, number: number),
  );
}

/// The source with its letter attached, unless it has one already.
CitationSource _withLetter(CitationSource s, String letter) {
  if (letter.isEmpty || !s.hasYear) return s;
  if (RegExp(r'[A-Za-z]$').hasMatch(s.year)) return s;
  return s.withYear('${s.year}$letter');
}

Ref _referenceText(CitationSource s, CitationStyle style, {int number = 1}) {
  switch (style) {
    case CitationStyle.apa:
      return _apa(s);
    case CitationStyle.mla:
      return _mla(s);
    case CitationStyle.harvard:
      return _harvard(s);
    case CitationStyle.chicago:
      return _chicagoBibliography(s);
    case CitationStyle.ieee:
      return _ieee(s, number);
    case CitationStyle.ama:
      return _ama(s, number);
    case CitationStyle.vancouver:
      return _vancouver(s, number);
    case CitationStyle.turabian:
      return _turabian(s);
  }
}

Ref _apa(CitationSource s) {
  final b = _Builder();
  // A title is italic when it names a whole work and roman when it names a
  // part of one: a book and a web page are whole, an article and a chapter
  // are parts.
  final italicTitle =
      s.kind != SourceKind.article && s.kind != SourceKind.chapter;
  final wholeWork = s.kind == SourceKind.book ||
      s.kind == SourceKind.report ||
      s.kind == SourceKind.thesis;

  if (s.hasAuthor) {
    b.addStopped(_apaNames(s.authors));
    b.space();
  } else if (s.title.isNotEmpty) {
    // No author: the title takes the author's place and the date follows it.
    b.addStopped(s.title, italic: italicTitle);
    b.space();
  }
  b.add(s.hasYear ? '(${s.year}).' : '(n.d.).');
  b.space();

  if (s.hasAuthor && s.title.isNotEmpty) {
    b.add(s.title, italic: italicTitle);
    // The edition sits inside the title's bracket, before the full stop.
    if (wholeWork && s.edition.isNotEmpty) {
      b.add(' (${editionLabel(s.edition)})');
    }
    b.add('.');
    b.space();
  }

  switch (s.kind) {
    case SourceKind.article:
      if (s.container.isNotEmpty) {
        b.add(s.container, italic: true);
        final vol = s.volume;
        final iss = s.issue;
        if (vol.isNotEmpty) {
          b.add(', ');
          b.add(vol, italic: true);
          if (iss.isNotEmpty) b.add('($iss)');
        }
        if (s.pages.isNotEmpty) b.add(', ${s.pages}');
        b.add('.');
        b.space();
      } else if (s.pages.isNotEmpty) {
        b.add('${s.pages}.');
        b.space();
      }
    case SourceKind.chapter:
      if (s.editors.isNotEmpty) {
        // Two editors take "&" between them and "Eds.": the twenty-source paper
        // printed "J. Metcalfe, A. Shimamura (Ed.)" for a book with two.
        final editors = parseNames(s.editors);
        final label = editors.length > 1 ? 'Eds.' : 'Ed.';
        b.add('In ${_apaEditors(s.editors)} ($label), ');
      } else {
        b.add('In ');
      }
      b.add(s.container.isEmpty ? '' : s.container, italic: true);
      if (s.pages.isNotEmpty) b.add(' (pp. ${s.pages})');
      b.add('.');
      b.space();
      if (s.publisher.isNotEmpty) {
        b.addStopped(s.publisher);
        b.space();
      }
    case SourceKind.web:
      if (s.container.isNotEmpty) {
        b.addStopped(s.container);
        b.space();
      }
    case SourceKind.report:
    case SourceKind.thesis:
      if (s.kind == SourceKind.thesis && s.publisher.isNotEmpty) {
        b.add('[Thesis]. ');
      }
      if (s.publisher.isNotEmpty) {
        b.addStopped(s.publisher);
        b.space();
      }
    case SourceKind.book:
      if (s.publisher.isNotEmpty) {
        b.addStopped(s.publisher);
        b.space();
      }
  }

  if (s.link.isNotEmpty) {
    // APA 7 prints a DOI or a URL and stops: no full stop after the link, in
    // either language. A period there is a character the reader would paste
    // into their document, and in Arabic it also lands to the left of "https"
    // where it reads as a typo rather than as punctuation.
    if (s.isWeb && s.accessDate.isNotEmpty) {
      b.add('Retrieved ${s.accessDate}, from ${s.link}');
    } else {
      b.add(s.link);
    }
  }
  return _tidy(b);
}

String _apaEditors(String raw) {
  final names = parseNames(raw);
  if (names.isEmpty) return raw;
  final natural = names.map((n) => n.natural()).toList();
  if (natural.length == 1) return natural.first;
  // Two editors take no comma before the ampersand; three or more do, which is
  // APA's own split between a pair and a list.
  final amp = _lastJoin(natural, latin: '& ');
  if (natural.length == 2) return '${natural.first} $amp${natural.last}';
  return '${natural.sublist(0, natural.length - 1).join(', ')}, $amp${natural.last}';
}

Ref _mla(CitationSource s) {
  final b = _Builder();
  if (s.hasAuthor) {
    b.addStopped(_mlaNames(s.authors));
    b.space();
  }

  // MLA puts a part of a work in quotation marks and a whole work in italics.
  // A web page is a part: its title is quoted even though the page stands alone.
  final quotedTitle = s.kind == SourceKind.article ||
      s.kind == SourceKind.chapter ||
      s.kind == SourceKind.web;
  if (s.title.isNotEmpty) {
    // MLA wants headline style on every title, the same rule Chicago uses.
    if (quotedTitle) {
      // The full stop belongs inside the closing quotation mark.
      b.add('"${headlineCase(s.title)}."');
    } else {
      b.addStopped(headlineCase(s.title), italic: true);
    }
    b.space();
  }

  // MLA calls the thing that holds the work its container, and the container is
  // always italic, whether that is a journal, an edited book or a whole site.
  switch (s.kind) {
    case SourceKind.article:
      if (s.container.isNotEmpty) b.add(s.container, italic: true);
      if (s.volume.isNotEmpty) b.add(', vol. ${s.volume}');
      if (s.issue.isNotEmpty) b.add(', no. ${s.issue}');
      if (s.hasYear) b.add(', ${s.year}');
      if (s.pages.isNotEmpty) b.add(', pp. ${s.pages}');
      b.add('.');
    case SourceKind.chapter:
      // The container is a title: headline case, the same as the chapter title
      // above it. Sentence case here made one reference disagree with itself.
      if (s.container.isNotEmpty) b.add(headlineCase(s.container), italic: true);
      if (s.editors.isNotEmpty) b.add(', edited by ${_fullNames(s.editors)}');
      if (s.publisher.isNotEmpty) b.add(', ${s.publisher}');
      if (s.hasYear) b.add(', ${s.year}');
      if (s.pages.isNotEmpty) b.add(', pp. ${s.pages}');
      b.add('.');
    case SourceKind.web:
      if (s.container.isNotEmpty) b.add(s.container);
      if (s.hasYear) {
        // MLA separates the site, the date and the URL with commas.
        b.add(s.container.isEmpty ? s.year : ', ${s.year}');
      }
    case SourceKind.book:
    case SourceKind.report:
    case SourceKind.thesis:
      if (s.edition.isNotEmpty) b.add('${editionLabel(s.edition)} ');
      if (s.publisher.isNotEmpty) {
        b.add(s.publisher);
        if (s.hasYear) {
          b.add(', ${s.year}.');
        } else {
          b.add('.');
        }
      } else if (s.hasYear) {
        b.add('${s.year}.');
      }
  }

  if (s.link.isNotEmpty) {
    b.add(s.isWeb ? ', ${s.link}.' : ' ${s.link}.');
  }
  if (s.isWeb && s.accessDate.isNotEmpty) {
    b.add(' Accessed ${s.accessDate}.');
  }
  return _tidy(b);
}

/// NLM drops the repeated leading digits of a page range: 284-287 prints as
/// 284-7, while 331A-333A keeps both ends because the letters are in the way.
/// Only a range of plain numbers of equal length is shortened.
String _nlmPages(String raw) {
  final text = raw.trim();
  final parts = text.split(RegExp(r'[\u2013\u2014-]'));
  if (parts.length != 2) return text;
  final a = parts[0].trim();
  final b = parts[1].trim();
  if (a.isEmpty || b.isEmpty) return text;
  if (!RegExp(r'^\d+$').hasMatch(a) || !RegExp(r'^\d+$').hasMatch(b)) {
    return text;
  }
  if (a.length != b.length || a.length < 2) return text;
  var shared = 0;
  while (shared < a.length - 1 && a[shared] == b[shared]) {
    shared++;
  }
  if (shared == 0) return text;
  final tail = b.substring(shared);
  if (tail.isEmpty) return text;
  return '$a\u2013$tail';
}

String _fullNames(String raw) {
  final names = parseNames(raw);
  if (names.isEmpty) return raw;
  final full = names.map((n) => n.naturalFull()).toList();
  if (full.length == 1) return full.first;
  // "edited by Janet Metcalfe and Arthur Shimamura": a comma between two names
  // here reads as a list of three, which is what the twenty-source paper showed.
  if (full.length == 2) return '${full.first} ${_lastJoin(full)}${full.last}';
  return '${full.sublist(0, full.length - 1).join(', ')}, '
      '${_lastJoin(full)}${full.last}';
}

Ref _harvard(CitationSource s) {
  final b = _Builder();
  if (s.hasAuthor) {
    b.add(_harvardNames(s.authors));
  }
  final date = s.hasYear ? s.year : 'no date';
  b.add(s.hasAuthor ? ' ($date)' : '($date)');
  b.space();

  final quoted = s.kind == SourceKind.article || s.kind == SourceKind.chapter;
  if (s.title.isNotEmpty) {
    if (quoted) {
      b.add("'${s.title}'");
    } else {
      b.add(s.title, italic: true);
    }
  }

  switch (s.kind) {
    case SourceKind.article:
      if (s.container.isNotEmpty) b.add(', ${s.container}', italic: true);
      if (s.volume.isNotEmpty) {
        b.add(', ${s.volume}');
        if (s.issue.isNotEmpty) b.add('(${s.issue})');
      }
      if (s.pages.isNotEmpty) b.add(', pp. ${s.pages}');
      b.add('.');
    case SourceKind.chapter:
      if (s.editors.isNotEmpty) b.add(', in ${_fullNames(s.editors)} (ed.) ');
      if (s.container.isNotEmpty) b.add(s.container, italic: true);
      if (s.place.isNotEmpty || s.publisher.isNotEmpty) {
        b.add('. ${s.place}${s.place.isNotEmpty && s.publisher.isNotEmpty ? ': ' : ''}${s.publisher}');
      }
      if (s.pages.isNotEmpty) b.add(', pp. ${s.pages}');
      b.add('.');
    case SourceKind.book:
    case SourceKind.report:
    case SourceKind.thesis:
      // "2nd ed." already ends with a full stop, so the separator before the
      // publisher is a space: the twenty-source paper printed "2nd ed.. London".
      final edition = editionLabel(s.edition);
      final editionStops = edition.endsWith('.');
      // The title above carries no full stop of its own, so the edition needs
      // one in front of it: "Memory and the classroom. 2nd ed. London".
      if (edition.isNotEmpty) b.add('. $edition');
      if (s.place.isNotEmpty || s.publisher.isNotEmpty) {
        b.add('${editionStops ? ' ' : '. '}${s.place}${s.place.isNotEmpty && s.publisher.isNotEmpty ? ': ' : ''}${s.publisher}');
      }
      b.add('.');
    case SourceKind.web:
      b.add('.');
  }

  if (s.doi.isNotEmpty) {
    b.add(' doi: ${s.doi.replaceFirst('https://doi.org/', '')}.');
  } else if (s.url.isNotEmpty) {
    b.add(' Available at: ${s.url}');
    if (s.accessDate.isNotEmpty) {
      b.add(' (Accessed: ${s.accessDate})');
    }
    b.add('.');
  }
  return _tidy(b);
}

Ref _chicagoBibliography(CitationSource s) {
  final b = _Builder();
  if (s.hasAuthor) {
    b.addStopped(_chicagoNames(s.authors));
    b.space();
  } else if (s.title.isNotEmpty) {
    b.addStopped(headlineCase(s.title), italic: s.kind != SourceKind.article);
    b.space();
  }

  final quoted = s.kind == SourceKind.article || s.kind == SourceKind.chapter;
  if (s.title.isNotEmpty && s.hasAuthor) {
    if (quoted) {
      b.add('"${headlineCase(s.title)}."');
    } else {
      b.addStopped(headlineCase(s.title), italic: true);
    }
    b.space();
  }

  final year = s.hasYear ? s.year : 'n.d.';
  switch (s.kind) {
    case SourceKind.article:
      if (s.container.isNotEmpty) b.add(s.container, italic: true);
      if (s.volume.isNotEmpty) b.add(' ${s.volume}');
      if (s.issue.isNotEmpty) b.add(', no. ${s.issue}');
      b.add(' ($year)');
      if (s.pages.isNotEmpty) b.add(': ${s.pages}');
      b.add('.');
    case SourceKind.chapter:
      // The book that holds the chapter is a title too: sentence case here made
      // one reference disagree with itself, "The Narrative of My Captivity" in
      // headline case followed by "The making of the American essay".
      if (s.container.isNotEmpty) b.add('In ', italic: false);
      b.add(headlineCase(s.container), italic: true);
      if (s.editors.isNotEmpty) b.add(', edited by ${_fullNames(s.editors)}');
      if (s.pages.isNotEmpty) b.add(', ${s.pages}');
      b.add('.');
      if (s.place.isNotEmpty || s.publisher.isNotEmpty) {
        b.add(' ${s.place}${s.place.isNotEmpty && s.publisher.isNotEmpty ? ': ' : ''}${s.publisher},');
      }
      b.add(' $year.');
    case SourceKind.book:
    case SourceKind.report:
    case SourceKind.thesis:
      // "2nd ed." closes with a full stop, and Chicago then puts a space before
      // the place: "2nd ed. London: Routledge". Without the space it printed
      // "2nd ed.London", which is the kind of thing only reading it finds.
      if (s.edition.isNotEmpty) b.add(' ${editionLabel(s.edition)} ');
      if (s.place.isNotEmpty || s.publisher.isNotEmpty) {
        b.add('${s.place}${s.place.isNotEmpty && s.publisher.isNotEmpty ? ': ' : ''}${s.publisher},');
      }
      b.add(' $year.');
    case SourceKind.web:
      if (s.container.isNotEmpty) b.add(s.container);
      // The title above already closed with a full stop, so a second one here
      // printed "Teachers Standards.." in the twenty-source paper.
      if (!b.toString().trimRight().endsWith('.')) b.add('.');
      if (s.accessDate.isNotEmpty) b.add(' Accessed ${s.accessDate}.');
  }

  if (s.link.isNotEmpty) b.add(' ${s.link}.');
  return _tidy(b);
}

/// The full first note for Chicago's notes form, which is what a Chicago user
/// actually pastes into the page rather than into the list at the end.
Ref chicagoNote(CitationSource s, {int number = 1, String page = ''}) {
  final b = _Builder();
  b.add('$number. ');
  if (s.hasAuthor) {
    b.add(s.authors.first.naturalFull());
    if (s.authors.length > 1) b.add(' et al.');
  }
  if (s.title.isNotEmpty) {
    if (s.hasAuthor) b.add(', ');
    // The note is a title too: if the bibliography entry carries headline case
    // and the note above it does not, the card contradicts itself.
    b.add(headlineCase(s.title), italic: s.kind != SourceKind.article);
  }
  final year = s.hasYear ? s.year : 'n.d.';
  if (s.place.isNotEmpty || s.publisher.isNotEmpty) {
    b.add(' (${s.place}${s.place.isNotEmpty && s.publisher.isNotEmpty ? ': ' : ''}${s.publisher}, $year)');
  } else {
    b.add(' ($year)');
  }
  if (page.isNotEmpty) b.add(', $page');
  b.add('.');
  if (s.link.isNotEmpty) b.add(' ${s.link}.');
  return _tidy(b);
}

Ref _ieee(CitationSource s, int number) {
  final b = _Builder();
  b.add('[$number] ');
  if (s.hasAuthor) {
    b.add('${_ieeeNames(s.authors)}, ');
  }
  final quoted = s.kind == SourceKind.article || s.kind == SourceKind.chapter;
  if (s.title.isNotEmpty) {
    if (quoted) {
      b.add('"${s.title},"');
    } else {
      b.add(s.title, italic: true);
      // IEEE closes a book title with a comma only when the edition follows.
      b.add(s.edition.isNotEmpty ? ',' : '.');
    }
    b.space();
  }
  final year = s.hasYear ? s.year : 'n.d.';
  switch (s.kind) {
    case SourceKind.article:
      if (s.container.isNotEmpty) b.add('${s.container}, ');
      if (s.volume.isNotEmpty) b.add('vol. ${s.volume}, ');
      if (s.issue.isNotEmpty) b.add('no. ${s.issue}, ');
      if (s.pages.isNotEmpty) b.add('pp. ${s.pages}, ');
      b.add('$year.');
    case SourceKind.chapter:
      if (s.container.isNotEmpty) b.add('in ', italic: false);
      b.add(headlineCase(s.container), italic: true);
      if (s.container.isNotEmpty) b.add(', ');
      if (s.editors.isNotEmpty) b.add('${_ieeeEditors(s.editors)}, Ed. ');
      if (s.place.isNotEmpty) b.add('${s.place}: ');
      if (s.publisher.isNotEmpty) b.add('${s.publisher}, ');
      b.add(year);
      if (s.pages.isNotEmpty) b.add(', pp. ${s.pages}');
      b.add('.');
    case SourceKind.book:
    case SourceKind.report:
    case SourceKind.thesis:
      if (s.edition.isNotEmpty) b.add('${editionLabel(s.edition)} ');
      if (s.place.isNotEmpty) b.add('${s.place}: ');
      if (s.publisher.isNotEmpty) b.add('${s.publisher}, ');
      b.add('$year.');
    case SourceKind.web:
      if (s.container.isNotEmpty) b.add('${s.container}. ');
      if (s.accessDate.isNotEmpty) b.add('Accessed: ${s.accessDate}. ');
      b.add('[Online].');
  }

  if (s.doi.isNotEmpty) {
    b.add(' doi: ${s.doi.replaceFirst('https://doi.org/', '')}.');
  } else if (s.url.isNotEmpty) {
    b.add(' Available: ${s.url}');
  }
  return _tidy(b);
}

String _ieeeEditors(String raw) {
  final names = parseNames(raw);
  if (names.isEmpty) return raw;
  return names.map((n) => n.natural()).join(', ');
}

/// Collapses the double spaces a dropped field can leave and trims the ends,
/// then rebuilds the spans so the text and the italics still line up.
Ref _tidy(_Builder b) {
  final spans = <RefSpan>[];
  for (final span in b.build().spans) {
    var text = span.text.replaceAll(RegExp(r' {2,}'), ' ');
    if (spans.isEmpty) {
      text = text.replaceFirst(RegExp(r'^ '), '');
    } else if (spans.last.text.endsWith(' ') && text.startsWith(' ')) {
      // Two spans that each end and start with a space meet in the middle and
      // print as a double space, which a pasted reference would carry along.
      text = text.replaceFirst(RegExp(r'^ +'), '');
    }
    if (text.isEmpty) continue;
    spans.add(RefSpan(text, italic: span.italic));
  }
  if (spans.isEmpty) return const Ref([RefSpan('')]);
  final last = spans.removeLast();
  final trimmed = last.text.replaceFirst(RegExp(r'\s+$'), '');
  spans.add(RefSpan(trimmed, italic: last.italic));
  // A span that ends in a space and is followed by a stopped span would print
  // " ." - move the punctuation instead.
  final out = <RefSpan>[];
  for (var i = 0; i < spans.length; i++) {
    var text = spans[i].text;
    if (i > 0 && RegExp(r'^[.,;:]').hasMatch(text)) {
      final prev = out.removeLast();
      out.add(RefSpan(prev.text.replaceFirst(RegExp(r' $'), ''), italic: prev.italic));
    }
    out.add(RefSpan(text, italic: spans[i].italic));
  }
  return Ref(List.unmodifiable(out));
}

/// AMA 11: family name then initials, no full stops, comma separated. Six names
/// are all listed; from seven the first three carry an et al.
String _amaNames(List<PersonName> names) {
  if (names.isEmpty) return '';
  String one(PersonName n) {
    final i = n.initials().replaceAll('.', '').replaceAll(' ', '');
    return i.isEmpty ? n.family : '${n.family} $i';
  }

  if (names.length <= 6) return names.map(one).join(', ');
  return '${names.take(3).map(one).join(', ')}, et al';
}

/// Vancouver: the same shape as AMA, but the first six are listed before et al.
String _vancouverNames(List<PersonName> names) {
  if (names.isEmpty) return '';
  String one(PersonName n) {
    final i = n.initials().replaceAll('.', '').replaceAll(' ', '');
    return i.isEmpty ? n.family : '${n.family} $i';
  }

  if (names.length <= 6) return names.map(one).join(', ');
  return '${names.take(6).map(one).join(', ')}, et al';
}

/// AMA 11. Numbered in the order of first citation, so the reference itself
/// carries no number here: the list numbers it.
///
/// Article: Author. Title of article. Journal. Year;volume(issue):pages. doi:
/// Book: Author. Title. Edition. Place: Publisher; Year.
/// Chapter: Author. Chapter. In: Editor, ed. Book. Place: Publisher; Year:pages.
Ref _ama(CitationSource s, int number) {
  final b = _Builder();
  b.add('$number. ');
  if (s.hasAuthor) {
    b.addStopped(_amaNames(s.authors));
    b.space();
  } else if (s.title.isNotEmpty) {
    b.addStopped(s.title);
    b.space();
  }
  final year = s.hasYear ? s.year : 'n.d.';
  switch (s.kind) {
    case SourceKind.article:
      if (s.title.isNotEmpty) {
        b.addStopped(s.title);
        b.space();
      }
      if (s.container.isNotEmpty) {
        // AMA abbreviates the journal, and only with the NLM Catalog's own
        // abbreviation: see lib/data/nlm.dart.
        b.addStopped(nlmAbbreviation(s.container) ?? s.container, italic: true);
        b.space();
      }
      b.add(year);
      if (s.volume.isNotEmpty) {
        b.add(';${s.volume}');
        if (s.issue.isNotEmpty) b.add('(${s.issue})');
      }
      if (s.pages.isNotEmpty) b.add(':${s.pages}');
      b.add('.');
    case SourceKind.chapter:
      if (s.title.isNotEmpty) {
        b.addStopped(s.title);
        b.space();
      }
      if (s.container.isNotEmpty) {
        b.add('In: ');
        if (s.editors.isNotEmpty) {
          final eds = parseNames(s.editors);
          b.add('${_amaNames(eds)}, ${eds.length > 1 ? 'eds' : 'ed'}. ');
        }
        b.addStopped(headlineCase(s.container), italic: true);
        b.space();
      }
      if (s.place.isNotEmpty || s.publisher.isNotEmpty) {
        b.add('${s.place}${s.place.isNotEmpty && s.publisher.isNotEmpty ? ': ' : ''}${s.publisher}');
      }
      b.add('; $year');
      if (s.pages.isNotEmpty) b.add(':${s.pages}');
      b.add('.');
    case SourceKind.book:
    case SourceKind.report:
    case SourceKind.thesis:
      if (s.title.isNotEmpty) {
        // AMA capitalises the title of a whole work and leaves an article title
        // in sentence case. That split is what a student misses.
        b.addStopped(headlineCase(s.title), italic: true);
        b.space();
      }
      if (s.edition.isNotEmpty) b.add('${editionLabel(s.edition)} ');
      if (s.place.isNotEmpty || s.publisher.isNotEmpty) {
        b.add('${s.place}${s.place.isNotEmpty && s.publisher.isNotEmpty ? ': ' : ''}${s.publisher}');
      }
      b.add('; $year.');
    case SourceKind.web:
      if (s.title.isNotEmpty) {
        b.addStopped(s.title);
        b.space();
      }
      if (s.container.isNotEmpty) {
        b.addStopped(s.container);
        b.space();
      }
      if (s.accessDate.isNotEmpty) b.add('Accessed ${s.accessDate}. ');
      if (s.url.isNotEmpty) b.add(s.url);
  }
  if (s.doi.isNotEmpty) {
    b.add(' doi: ${s.doi.replaceFirst('https://doi.org/', '')}');
  }
  return _tidy(b);
}

/// Vancouver, the ICMJE/NLM form the medical journals ask for.
///
/// Article: Author. Title of article. Journal. Year;volume(issue):pages.
/// Book: Author. Title. Edition. Place: Publisher; Year.
Ref _vancouver(CitationSource s, int number) {
  final b = _Builder();
  b.add('$number. ');
  if (s.hasAuthor) {
    b.addStopped(_vancouverNames(s.authors));
    b.space();
  } else if (s.title.isNotEmpty) {
    b.addStopped(s.title);
    b.space();
  }
  final year = s.hasYear ? s.year : 'n.d.';
  switch (s.kind) {
    case SourceKind.article:
      if (s.title.isNotEmpty) {
        b.addStopped(s.title);
        b.space();
      }
      if (s.container.isNotEmpty) {
        b.addStopped(nlmAbbreviation(s.container) ?? s.container, italic: true);
        b.space();
      }
      b.add(year);
      if (s.volume.isNotEmpty) {
        b.add(';${s.volume}');
        if (s.issue.isNotEmpty) b.add('(${s.issue})');
      }
      if (s.pages.isNotEmpty) b.add(':${_nlmPages(s.pages)}');
      b.add('.');
    case SourceKind.chapter:
      if (s.title.isNotEmpty) {
        b.addStopped(s.title);
        b.space();
      }
      if (s.container.isNotEmpty) {
        b.add('In: ');
        if (s.editors.isNotEmpty) {
          final eds = parseNames(s.editors);
          // One editor is an editor, not "editors": the plural was hard-coded
          // here while AMA two lines away read the count.
          b.add('${_vancouverNames(eds)}, ${eds.length > 1 ? 'editors' : 'editor'}. ');
        }
        b.addStopped(s.container);
        b.space();
      }
      if (s.place.isNotEmpty || s.publisher.isNotEmpty) {
        b.add('${s.place}${s.place.isNotEmpty && s.publisher.isNotEmpty ? ': ' : ''}${s.publisher}');
      }
      b.add('; $year');
      // A chapter's pages take "p." after the year, not the colon an article
      // uses: Deakin's Vancouver guide is explicit that "p." marks a chapter
      // page range and is not used for a periodical.
      if (s.pages.isNotEmpty) b.add('. p. ${_nlmPages(s.pages)}');
      b.add('.');
    case SourceKind.book:
    case SourceKind.report:
    case SourceKind.thesis:
      if (s.title.isNotEmpty) {
        b.addStopped(s.title);
        b.space();
      }
      if (s.edition.isNotEmpty) b.add('${editionLabel(s.edition)} ');
      if (s.place.isNotEmpty || s.publisher.isNotEmpty) {
        b.add('${s.place}${s.place.isNotEmpty && s.publisher.isNotEmpty ? ': ' : ''}${s.publisher}');
      }
      b.add('; $year.');
    case SourceKind.web:
      if (s.title.isNotEmpty) {
        b.addStopped(s.title);
        b.space();
      }
      if (s.container.isNotEmpty) {
        b.addStopped(s.container);
        b.space();
      }
      if (s.accessDate.isNotEmpty) b.add('Accessed ${s.accessDate}. ');
      if (s.url.isNotEmpty) b.add(s.url);
  }
  if (s.doi.isNotEmpty) {
    b.add(' doi: ${s.doi.replaceFirst('https://doi.org/', '')}');
  }
  return _tidy(b);
}

/// Turabian author-date: the Chicago bibliography with the year moved up behind
/// the author, which is the whole difference a student has to get right.
///
/// Book: Family, Given. Year. Title. Place: Publisher.
/// Article: Family, Given. Year. "Title." Journal Volume (Issue): pages.
Ref _turabian(CitationSource s) {
  final b = _Builder();
  final year = s.hasYear ? s.year : 'n.d.';
  if (s.hasAuthor) {
    b.addStopped(_chicagoNames(s.authors));
    b.space();
  } else if (s.title.isNotEmpty) {
    b.addStopped(s.title, italic: s.kind != SourceKind.article);
    b.space();
  }
  b.add('$year.');
  b.space();
  final quoted = s.kind == SourceKind.article || s.kind == SourceKind.chapter;
  if (s.title.isNotEmpty && s.hasAuthor) {
    if (quoted) {
      b.add('"${headlineCase(s.title)}."');
    } else {
      b.addStopped(headlineCase(s.title), italic: true);
    }
    b.space();
  }
  switch (s.kind) {
    case SourceKind.article:
      if (s.container.isNotEmpty) b.add(s.container, italic: true);
      if (s.volume.isNotEmpty) b.add(' ${s.volume}');
      if (s.issue.isNotEmpty) b.add(' (${s.issue})');
      if (s.pages.isNotEmpty) b.add(': ${s.pages}');
      b.add('.');
    case SourceKind.chapter:
      if (s.container.isNotEmpty) b.add('In ');
      b.add(headlineCase(s.container), italic: true);
      if (s.editors.isNotEmpty) b.add(', edited by ${_fullNames(s.editors)}');
      if (s.pages.isNotEmpty) b.add(', ${s.pages}');
      b.add('.');
      if (s.place.isNotEmpty || s.publisher.isNotEmpty) {
        b.add(' ${s.place}${s.place.isNotEmpty && s.publisher.isNotEmpty ? ': ' : ''}${s.publisher}.');
      }
    case SourceKind.book:
    case SourceKind.report:
    case SourceKind.thesis:
      if (s.edition.isNotEmpty) b.add(' ${editionLabel(s.edition)}');
      if (s.place.isNotEmpty || s.publisher.isNotEmpty) {
        b.add(' ${s.place}${s.place.isNotEmpty && s.publisher.isNotEmpty ? ': ' : ''}${s.publisher}.');
      }
    case SourceKind.web:
      if (s.container.isNotEmpty) b.add('${s.container}.');
      // The title above already closes with a full stop, so the access note
      // follows it rather than printing a second one.
      if (s.accessDate.isNotEmpty) b.add(' Accessed ${s.accessDate}.');
  }
  if (s.link.isNotEmpty) b.add(' ${s.link}.');
  return _tidy(b);
}

// ---------------------------------------------------------------------------
// In-text citations
// ---------------------------------------------------------------------------

/// How a source is pointed at inside the sentence. Every style has two forms -
/// parenthetical and narrative - and the app offers both because a student
/// switches between them mid-paragraph.
Ref inTextCitation(
  CitationSource s,
  CitationStyle style, {
  bool narrative = false,
  String page = '',
  int number = 1,
  String letter = '',
}) {
  return _inScript(_inTextCitation(
    s,
    style,
    narrative: narrative,
    page: page,
    number: number,
    letter: letter,
  ));
}

/// The in-text forms, in the style's own punctuation. The caller above puts the
/// result into the script of the names, so a bracket around Arabic authors
/// carries the Arabic comma: «(إدريس ورحمن، 2024)».
Ref _inTextCitation(
  CitationSource s,
  CitationStyle style, {
  bool narrative = false,
  String page = '',
  int number = 1,
  String letter = '',
}) {
  final source = _withLetter(s, letter);
  final year = source.hasYear ? source.year : 'n.d.';
  final family = s.hasAuthor ? s.authors.first.family : s.title;
  final twoNames = s.authors.length == 2;
  final threePlus = s.authors.length >= 3;
  final pagePart = page.trim().isEmpty ? '' : normalisePages(page.trim());
  // Two authors are joined by a word, and that word belongs to the language the
  // names are written in: APA prints "&" inside a bracket and "and" in a
  // sentence, and Arabic prints «و» in both.
  String pair(String latin) {
    final a = s.authors[0].family;
    final b = s.authors[1].family;
    return '$a ${_lastJoin([a, b], latin: latin)}$b';
  }

  switch (style) {
    case CitationStyle.apa:
      final who = !s.hasAuthor
          ? family
          : twoNames
              ? pair('& ')
              : threePlus
                  ? '${s.authors.first.family} et al.'
                  : s.authors.first.family;
      final pages = pagePart.isEmpty ? '' : ', p. $pagePart';
      if (narrative) {
        final name = !s.hasAuthor
            ? family
            : twoNames
                ? pair('and ')
                : threePlus
                    ? '${s.authors.first.family} et al.'
                    : s.authors.first.family;
        return Ref.of('$name ($year$pages)');
      }
      return Ref.of('($who, $year$pages)');
    case CitationStyle.mla:
      final who = !s.hasAuthor
          ? family
          : twoNames
              ? pair('and ')
              : threePlus
                  ? '${s.authors.first.family} et al.'
                  : s.authors.first.family;
      if (narrative) {
        return Ref.of(pagePart.isEmpty ? who : '$who ($pagePart)');
      }
      return Ref.of(pagePart.isEmpty ? '($who)' : '($who $pagePart)');
    case CitationStyle.harvard:
      final who = !s.hasAuthor
          ? family
          : twoNames
              ? pair('and ')
              : threePlus
                  ? '${s.authors.first.family} et al.'
                  : s.authors.first.family;
      final pages = pagePart.isEmpty ? '' : ', p. $pagePart';
      if (narrative) {
        final name = !s.hasAuthor
            ? family
            : twoNames
                ? pair('and ')
                : threePlus
                    ? '${s.authors.first.family} et al.'
                    : s.authors.first.family;
        return Ref.of('$name ($year$pages)');
      }
      return Ref.of('($who, $year$pages)');
    case CitationStyle.chicago:
      // Chicago points at a note, not at a bracket: the number is the citation
      // and the note carries the details.
      return Ref.of('[$number]');
    case CitationStyle.ieee:
      return Ref.of('[$number]');
    case CitationStyle.ama:
      // AMA puts a superscript number where the words are, so the reference
      // rides along with the sentence instead of interrupting it.
      if (narrative) {
        return Ref.of('$family${superscriptNumber(number)}');
      }
      return Ref.of(superscriptNumber(number));
    case CitationStyle.vancouver:
      if (narrative) return Ref.of('$family ($number)');
      return Ref.of('($number)');
    case CitationStyle.turabian:
      final who = !s.hasAuthor
          ? family
          : twoNames
              ? pair('and ')
              : threePlus
                  ? '${s.authors.first.family} et al.'
                  : s.authors.first.family;
      final pages = pagePart.isEmpty ? '' : ', $pagePart';
      if (narrative) return Ref.of('$who ($year$pages)');
      return Ref.of('($who $year$pages)');
  }
}

// ---------------------------------------------------------------------------
// The list
// ---------------------------------------------------------------------------

/// The order a bibliography is printed in. APA, MLA, Harvard and Chicago order
/// by the first author's family name and then by year; IEEE keeps the order the
/// sources were first cited, which for this app is the order they were added.
List<int> bibliographyOrder(List<CitationSource> sources, CitationStyle style) {
  final indexes = List<int>.generate(sources.length, (i) => i);
  // A numbered style keeps the order the sources came in, because the number is
  // the order of first citation. Sorting them would renumber the essay.
  if (style == CitationStyle.ieee ||
      style == CitationStyle.ama ||
      style == CitationStyle.vancouver) {
    return indexes;
  }
  indexes.sort((a, b) {
    final sa = sources[a];
    final sb = sources[b];
    final ka = sa.hasAuthor ? sa.authors.first.sortKey() : sa.title.toLowerCase();
    final kb = sb.hasAuthor ? sb.authors.first.sortKey() : sb.title.toLowerCase();
    final byName = ka.compareTo(kb);
    if (byName != 0) return byName;
    final ya = int.tryParse(sa.year) ?? 0;
    final yb = int.tryParse(sb.year) ?? 0;
    if (ya != yb) return ya.compareTo(yb);
    return sa.title.toLowerCase().compareTo(sb.title.toLowerCase());
  });
  return indexes;
}

/// True for the styles that tell two works apart by a letter after the year.
bool takesYearLetters(CitationStyle style) =>
    style == CitationStyle.apa ||
    style == CitationStyle.harvard ||
    style == CitationStyle.chicago ||
    style == CitationStyle.turabian;

/// The letter each source carries, one per index in [sources] order.
///
/// Two works by one author in one year are told apart by a letter after the
/// year - (2021a), (2021b) - and the letter follows the order the works appear
/// in the finished list, so the work that sorts first takes the a however it was
/// entered. A year the student typed with a letter already keeps it.
List<String> yearSuffixes(List<CitationSource> sources, CitationStyle style) {
  final out = List<String>.filled(sources.length, '');
  if (!takesYearLetters(style)) return out;
  final order = bibliographyOrder(sources, style);
  String keyOf(CitationSource s) {
    final who = s.authors.isEmpty
        ? s.title.toLowerCase()
        : s.authors.map((a) => a.sortKey()).join('|');
    final typed = RegExp(r'[A-Za-z]$').hasMatch(s.year) ? s.year : '';
    return '$who||${s.hasYear ? s.year : ''}||$typed';
  }

  final groups = <String, List<int>>{};
  for (final i in order) {
    if (!sources[i].hasYear) continue;
    groups.putIfAbsent(keyOf(sources[i]), () => []).add(i);
  }
  for (final group in groups.values) {
    if (group.length < 2) continue;
    for (var j = 0; j < group.length; j++) {
      if (j >= 26) break;
      out[group[j]] = String.fromCharCode(0x61 + j);
    }
  }
  return out;
}

/// The whole list, as one string ready to paste. IEEE numbers its entries; the
/// other styles leave the number off.
String bibliographyText(List<CitationSource> sources, CitationStyle style) {
  final order = bibliographyOrder(sources, style);
  final letters = yearSuffixes(sources, style);
  final lines = <String>[];
  for (var i = 0; i < order.length; i++) {
    final source = sources[order[i]];
    lines.add(
      referenceText(
        source,
        style,
        number: i + 1,
        letter: letters[order[i]],
      ).plain,
    );
  }
  return lines.join('\n\n');
}

/// What a reference is missing, in the words the app shows. A formatter that
/// stays quiet about a missing year produces a wrong reference silently; this
/// list is what turns the silence into a line on the screen.
class CitationWarning {
  const CitationWarning(this.field, this.en, this.ar);
  final String field;
  final String en;
  final String ar;
  String text(bool arabic) => arabic ? ar : en;
}

List<CitationWarning> citationWarnings(
  CitationSource s, {
  CitationStyle? style,
}) {
  final out = <CitationWarning>[];
  if (!s.hasAuthor) {
    out.add(const CitationWarning(
      'author',
      'No author: the title takes the author position.',
      'بلا مؤلف: ينتقل العنوان إلى موضع المؤلف.',
    ));
  }
  if (!s.hasYear) {
    out.add(const CitationWarning(
      'year',
      'No year: printed as n.d. rather than guessed.',
      'بلا سنة: تُطبع n.d. بدل التخمين.',
    ));
  }
  if (style == CitationStyle.apa && looksTitleCased(s.title)) {
    out.add(const CitationWarning(
      'titlecase',
      'APA prints a title in sentence case: a capital on the first word, the '
          'first word after a colon, and proper nouns. Check this title.',
      'APA تطبع العنوان بحروف صغيرة: حرف كبير في أول كلمة وبعد النقطتين وفي '
          'أسماء الأعلام. راجع هذا العنوان.',
    ));
  }
  if (style == CitationStyle.ama &&
      (s.kind == SourceKind.article || s.kind == SourceKind.chapter) &&
      looksTitleCased(s.title)) {
    out.add(const CitationWarning(
      'titlecase',
      'AMA prints an article title in sentence case: a capital on the first '
          'word and on proper nouns only, and none after the colon. Check this '
          'title.',
      'AMA تطبع عنوان المقال بحروف صغيرة: حرف كبير في أول كلمة وفي أسماء '
          'الأعلام فقط، ولا حرف كبير بعد النقطتين. راجع هذا العنوان.',
    ));
  }
  if (s.kind == SourceKind.article && s.container.isEmpty) {
    out.add(const CitationWarning(
      'journal',
      'A journal article needs the journal name.',
      'المقال يحتاج اسم الدورية.',
    ));
  }
  if (s.kind == SourceKind.chapter && s.container.isEmpty) {
    out.add(const CitationWarning(
      'journal',
      'A chapter needs the book title it sits in.',
      'الفصل يحتاج عنوان الكتاب الذي يضمه.',
    ));
  }
  if (s.kind == SourceKind.web && s.url.isEmpty && s.doi.isEmpty) {
    out.add(const CitationWarning(
      'url',
      'A web page needs its URL.',
      'صفحة الويب تحتاج رابطها.',
    ));
  }
  if (s.kind == SourceKind.article && s.doi.isEmpty && s.url.isEmpty) {
    out.add(const CitationWarning(
      'doi',
      'No DOI or URL: the article cannot be found from the list.',
      'لا DOI ولا رابط: لا يمكن الوصول إلى المقال من القائمة.',
    ));
  }
  if (s.url.isNotEmpty && s.doi.isNotEmpty) {
    out.add(const CitationWarning(
      'doi',
      'The DOI replaces the URL.',
      'الـ DOI يحل محل الرابط.',
    ));
  }
  return out;
}
