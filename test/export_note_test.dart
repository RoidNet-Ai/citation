import 'package:flutter_test/flutter_test.dart';

import 'package:citation/report/export.dart';

// The note at the foot of the export. Its words are pinned here before they are
// rendered, because the note is the only thing on the page that tells the
// reader a row could not be drawn.
void main() {
  test('nothing is said when every character was drawn', () {
    expect(undrawableNote(const [], false), '');
    expect(undrawableNote(const [], true), '');
  });

  test('one row is named as one row', () {
    expect(
      undrawableNote(const [4], false),
      '1 entry contains characters this export cannot draw: row 4.',
    );
    expect(
      undrawableNote(const [4], true),
      'صف واحد يحوي حروفًا لا يستطيع هذا التصدير رسمها: الصف 4.',
    );
  });

  test('several rows are counted and named', () {
    expect(
      undrawableNote(const [4, 11, 17], false),
      '3 entries contain characters this export cannot draw: rows 4, 11, 17.',
    );
    expect(
      undrawableNote(const [4, 11, 17], true),
      'الصفوف التي تحوي حروفًا لا يستطيع هذا التصدير رسمها (3): 4، 11، 17.',
    );
  });

  test('a long list is cut, and says how much it cut', () {
    final note = undrawableNote(List<int>.generate(14, (i) => i + 1), false);
    expect(note, startsWith('14 entries contain'));
    expect(note, contains('and 4 more.'));
  });
}
