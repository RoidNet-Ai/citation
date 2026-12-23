import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../data/store.dart';
import 'package:clock/clock.dart';

/// A report is a plain file on the phone: nothing is uploaded, nothing needs an
/// account, and the numbers on it are the numbers the app computed.
Future<File?> buildCsvReport(
  AppController c,
  List<Map<String, dynamic>> records,
) async {
  try {
    final fields = c.spec.fields;
    final buffer = StringBuffer();
    buffer.write('date,title');
    for (final field in fields) {
      buffer.write(',${_csv(field.id)}');
    }
    buffer.write('\n');
    for (final record in records) {
      final date = parseDate(record[c.spec.record.dateField]);
      buffer.write(_csv(date == null ? '' : isoDate(date)));
      buffer.write(',${_csv('${record[c.spec.record.titleField] ?? ''}')}');
      for (final field in fields) {
        buffer.write(',${_csv('${record[field.id] ?? ''}')}');
      }
      buffer.write('\n');
    }
    final dir = await getTemporaryDirectory();
    final file = File(p.join(dir.path, '${c.spec.id}-records.csv'));
    await file.writeAsString(buffer.toString());
    return file;
  } catch (_) {
    return null;
  }
}

String _csv(String value) {
  final needsQuotes = value.contains(',') || value.contains('"') || value.contains('\n');
  final escaped = value.replaceAll('"', '""');
  return needsQuotes ? '"$escaped"' : escaped;
}

const _monthsEn = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];
const _monthsAr = [
  'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
  'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
];

/// Whether a line should be laid out right to left.
///
/// The first letter that has a direction decides, which is how the Unicode bidi
/// algorithm picks a paragraph's direction: a cell that opens with Arabic is an
/// Arabic cell even when it ends with a Latin publisher and a year, and a cell
/// that opens in English stays an English cell with an Arabic name inside it.
/// Digits and punctuation are neutral and never decide on their own.
bool isRtlText(String text) {
  for (final rune in text.runes) {
    if (_isRtlLetter(rune)) return true;
    if (_isLatinLetter(rune)) return false;
  }
  return false;
}

bool _isRtlLetter(int rune) {
  for (final range in _rtlRanges) {
    if (rune >= range[0] && rune <= range[1]) return !_isNeutralInScript(rune);
  }
  return false;
}

/// The comma, the marks and the other signs that live inside the Arabic block
/// but carry no direction. A cell of nothing but a comma is not an Arabic cell,
/// and neither is a cell of diacritics with the letter missing.
bool _isNeutralInScript(int rune) =>
    rune == 0x060C || // Arabic comma
    rune == 0x061B || // Arabic semicolon
    rune == 0x061F || // Arabic question mark
    rune == 0x06D4 || // Arabic full stop
    (rune >= 0x064B && rune <= 0x065F) || // harakat
    rune == 0x0670 || // dagger alif
    (rune >= 0x06D6 && rune <= 0x06ED) || // Quranic marks
    (rune >= 0x05B0 && rune <= 0x05C7); // Hebrew points

const _rtlRanges = <List<int>>[
  [0x0590, 0x05FF], // Hebrew
  [0x0600, 0x06FF], // Arabic
  [0x0750, 0x077F], // Arabic Supplement
  [0x08A0, 0x08FF], // Arabic Extended-A
  [0xFB1D, 0xFB4F], // Hebrew presentation forms
  [0xFB50, 0xFDFF], // Arabic presentation forms A
  [0xFE70, 0xFEFF], // Arabic presentation forms B
];

bool _isLatinLetter(int rune) =>
    (rune >= 0x41 && rune <= 0x5A) ||
    (rune >= 0x61 && rune <= 0x7A) ||
    (rune >= 0xC0 && rune <= 0x24F);

/// What the foot of the document says when it could not draw some characters.
///
/// A script none of the bundled fonts covers prints as empty boxes, and a page
/// of boxes looks finished to anyone who does not read that script. This names
/// the rows that are affected, in the document's own language, as a statement
/// of fact: what it can do, and where it could not. It never marks the cell
/// itself, because a citation with a marker added is a corrupted citation.
String undrawableNote(List<int> rows, bool arabic) {
  if (rows.isEmpty) return '';
  const limit = 10;
  final shown = rows.take(limit).toList();
  final rest = rows.length - shown.length;
  if (arabic) {
    final list = shown.join('، ');
    final more = rest > 0 ? ' و$rest غيرها' : '';
    if (rows.length == 1) {
      return 'صف واحد يحوي حروفًا لا يستطيع هذا التصدير رسمها: الصف ${shown.first}.';
    }
    return 'الصفوف التي تحوي حروفًا لا يستطيع هذا التصدير رسمها '
        '(${rows.length}): $list$more.';
  }
  final list = shown.join(', ');
  final more = rest > 0 ? ' and $rest more' : '';
  if (rows.length == 1) {
    return '1 entry contains characters this export cannot draw: row ${shown.first}.';
  }
  return '${rows.length} entries contain characters this export cannot draw: '
      'rows $list$more.';
}

/// The date as the app writes it everywhere else: day, month name, year.
String _writtenDate(DateTime d, bool arabic) {
  final months = arabic ? _monthsAr : _monthsEn;
  return '${d.day} ${months[d.month - 1]} ${d.year}';
}

Future<File?> buildPdfReport(
  AppController c,
  List<Map<String, dynamic>> records,
) async {
  try {
    final arabic = c.arabic;
    final s = c.strings;
    // Both fonts are loaded whichever language the app is in, because a paper
    // can hold a source in the other script: one Arabic source in an English
    // export used to print as empty boxes. The font is chosen per run of text,
    // which is the only unit that can express a mixed paper.
    final latinBase =
        pw.Font.ttf(await rootBundle.load('assets/fonts/noto/NotoSans-Regular.ttf'));
    final latinBold =
        pw.Font.ttf(await rootBundle.load('assets/fonts/noto/NotoSans-Bold.ttf'));
    final arabicBase =
        pw.Font.ttf(await rootBundle.load('assets/fonts/almarai/Almarai-Regular.ttf'));
    final arabicBold =
        pw.Font.ttf(await rootBundle.load('assets/fonts/almarai/Almarai-Bold.ttf'));

    pw.Font fontFor(String text, {bool bold = false}) {
      final isArabic = RegExp(r'[\u0600-\u06FF]').hasMatch(text);
      if (isArabic) return bold ? arabicBold : arabicBase;
      return bold ? latinBold : latinBase;
    }

    // Whatever font a run starts in, the other one stands behind it, so a
    // single word in the other script cannot come out as empty boxes.
    List<pw.Font> fallbackFor(pw.Font chosen) {
      final others = [
        latinBase,
        latinBold,
        arabicBase,
        arabicBold,
      ].where((f) => !identical(f, chosen)).toList();
      return others;
    }

    pw.Widget cell(String text, {bool bold = false, double size = 9}) => pw.Padding(
          padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 3),
          child: pw.Text(
            text,
            // The direction is decided per cell, not per page: a paper written
            // in English can hold an Arabic source, and the export runs in
            // whichever language the app is set to. With the right direction
            // the PDF library reorders the line and joins the letters; without
            // it the same cell prints as disconnected letters in reverse, which
            // reads as nothing at all.
            textDirection:
                isRtlText(text) ? pw.TextDirection.rtl : pw.TextDirection.ltr,
            style: pw.TextStyle(
              font: fontFor(text, bold: bold),
              fontFallback: fallbackFor(fontFor(text, bold: bold)),
              fontSize: size,
              fontWeight: bold ? pw.FontWeight.bold : null,
            ),
          ),
        );

    final base = arabic ? arabicBase : latinBase;
    final bold = arabic ? arabicBold : latinBold;

    final doc = pw.Document(
      theme: pw.ThemeData.withFont(base: base, bold: bold),
    );

    final fields = c.spec.fields
        .where((f) => !f.isPhoto)
        .take(5)
        .toList();
    final total = records.fold<num>(0, (sum, r) => sum + c.amountOf(r));

    // The cells as they will be printed, so the note at the foot counts the
    // same rows the reader sees. The four bundled fonts between them decide
    // what can be drawn: a character none of them has comes out as an empty
    // box, and nothing else in the document would say so.
    final printedRows = <List<String>>[
      for (final record in records)
        [
          for (final field in fields) '${record[field.id] ?? ''}',
          if (c.spec.record.amountField.isNotEmpty)
            formatAmount(c.amountOf(record), c.currency),
        ],
    ];
    final coverage = [
      latinBase,
      latinBold,
      arabicBase,
      arabicBold,
    ].map((f) => TtfParser((f as pw.TtfFont).data)).toList();
    bool canDraw(String text) {
      for (final rune in text.runes) {
        if (rune < 0x20) continue;
        if (!coverage.any((p) => p.charToGlyphIndexMap.containsKey(rune))) {
          return false;
        }
      }
      return true;
    }

    final undrawableRows = <int>[
      for (var i = 0; i < printedRows.length; i++)
        if (!printedRows[i].every(canDraw)) i + 1,
    ];

    // The font follows the words actually written. Choosing it from an empty
    // string drew an Arabic month name in the Latin font, and the Arabic export
    // printed ديسمبر as five empty boxes.
    final subtitle =
        '${s.t('tabRecords')} · ${_writtenDate(clock.now(), arabic)}';
    final subtitleFont = fontFor(subtitle, bold: false);

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        textDirection: arabic ? pw.TextDirection.rtl : pw.TextDirection.ltr,
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(c.spec.name(arabic),
                    style: pw.TextStyle(font: bold, fontSize: 20)),
                pw.SizedBox(height: 4),
                pw.Text(
                  // Written out, like every other date the app prints: the one
                  // document that leaves the app should not be the one that
                  // still says 2026-12-20.
                  subtitle,
                  style: pw.TextStyle(
                    font: subtitleFont,
                    fontFallback: fallbackFor(subtitleFont),
                    fontSize: 10,
                    color: PdfColors.grey700,
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Table(
            // The record's own title used to be printed as a column of its own
            // and again as the Title field, so half the width went on the same
            // words twice and Year and Type were starved: "2 0 2 1", "art icl e".
            columnWidths: const {
              0: pw.FlexColumnWidth(3),
              1: pw.FlexColumnWidth(2.6),
              2: pw.FlexColumnWidth(1),
              3: pw.FlexColumnWidth(1.4),
              4: pw.FlexColumnWidth(3),
            },
            children: [
              pw.TableRow(
                decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                children: [
                  for (final field in fields) cell(field.label(arabic), bold: true, size: 9.5),
                  if (c.spec.record.amountField.isNotEmpty)
                    cell(s.t('total'), bold: true, size: 9.5),
                ],
              ),
              for (final row in printedRows)
                pw.TableRow(
                  children: [for (final text in row) cell(text)],
                ),
            ],
          ),
          pw.SizedBox(height: 10),
          if (c.spec.record.amountField.isNotEmpty)
            pw.Text(
              '${s.t('total')}: ${formatAmount(total, c.currency)}',
              style: pw.TextStyle(font: bold, fontSize: 12),
            ),
          if (undrawableRows.isNotEmpty) ...[
            pw.SizedBox(height: 6),
            pw.Text(
              undrawableNote(undrawableRows, arabic),
              style: pw.TextStyle(
                font: fontFor(undrawableNote(undrawableRows, arabic)),
                fontFallback: fallbackFor(
                  fontFor(undrawableNote(undrawableRows, arabic)),
                ),
                fontSize: 8,
                color: PdfColors.grey700,
              ),
            ),
          ],
          pw.SizedBox(height: 6),
          pw.Text(
            s.t('privacyBody'),
            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
          ),
        ],
      ),
    );

    final dir = await getTemporaryDirectory();
    final file = File(p.join(dir.path, '${c.spec.id}-records.pdf'));
    await file.writeAsBytes(await doc.save());
    return file;
  } catch (_) {
    return null;
  }
}

Future<File> backupFile(AppController c) async {
  final dir = await getTemporaryDirectory();
  final file = File(p.join(dir.path, '${c.spec.id}-backup.json'));
  await file.writeAsString(c.backupJson());
  return file;
}

Future<void> shareFile(File file, {required String subject}) async {
  await SharePlus.instance.share(
    ShareParams(files: [XFile(file.path)], subject: subject),
  );
}
