import 'package:flutter_test/flutter_test.dart';

import 'package:citation/report/export.dart';

// The direction of a cell decides whether its letters are joined and ordered at
// all: the PDF library only reorders and shapes a line when it is told the line
// runs right to left. These are the cells a real paper holds, with the answer
// written down before the code was run.
void main() {
  test('an Arabic cell runs right to left', () {
    expect(isRtlText('المراجع في البحث العربي'), isTrue);
    expect(isRtlText('دار النشر'), isTrue);
    expect(isRtlText('محمـــد'), isTrue, reason: 'a tatweel does not change it');
    expect(isRtlText('السلام عليكم'), isTrue);
  });

  test('a Latin cell stays left to right', () {
    expect(isRtlText('Smith, John'), isFalse);
    expect(isRtlText('Journal of Advanced Nursing'), isFalse);
    expect(isRtlText('Routledge'), isFalse);
  });

  test('the first letter with a direction decides, as in the bidi algorithm', () {
    // A reference that opens in Arabic and ends with a Latin publisher and a
    // year is an Arabic reference.
    expect(isRtlText('أحمد شوقي، Diwan, 1932، القاهرة'), isTrue);
    // An English sentence that names an Arabic source stays an English cell.
    expect(isRtlText('Sources include المراجع العربية and Zotero, 2021.'),
        isFalse);
  });

  test('digits and punctuation decide nothing on their own', () {
    expect(isRtlText('2020'), isFalse);
    expect(isRtlText('100-110'), isFalse);
    expect(isRtlText(''), isFalse);
    expect(isRtlText('، '), isFalse);
  });
}
