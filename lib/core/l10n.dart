/// Every user-facing line goes through one table per language. Arabic is
/// written as Arabic, not as English word order with Arabic words.
class L {
  L(this.code, this._map);
  final String code;
  final Map<String, String> _map;

  String t(String key, [Map<String, String> args = const {}]) {
    var value = _map[key] ?? baseStrings['en']![key] ?? key;
    args.forEach((k, v) => value = value.replaceAll('{$k}', v));
    return d(value);
  }

  /// A counted noun, in the form its count asks for. Arabic has four: one,
  /// two, three to ten, and eleven and up. A sentence written for one number is
  /// wrong for the next, which is how "{n} سجلات" reached a limit of 15.
  /// The table carries the four forms as key.one, key.two, key.few, key.many;
  /// English uses one and many.
  String tn(String key, int n) {
    final v = n.abs();
    // Nothing is its own form. A count of zero was reading as the three-to-ten
    // plural, which is wrong in both languages and only latent while every
    // counted line is guarded above zero.
    final form = v == 0
        ? 'zero'
        : !isArabic
            ? (v == 1 ? 'one' : 'many')
            : (v == 1 ? 'one' : (v == 2 ? 'two' : (v <= 10 ? 'few' : 'many')));
    // A table carries four forms, so a category can be missing. The chain ends
    // at the key name rather than printing it earlier: a missing string must
    // never put a key on the screen. Exact form, then the forms that read
    // acceptably for any count, then the bare key, then the key name.
    //
    // Known and deliberate: the app's own map is tried for few and many before
    // the base table is tried for the exact form, so an app that overrides few
    // without zero would get its own few instead of the base's zero. No app
    // overrides those keys today. When this function is next touched, try the
    // exact form in both maps first.
    final forms = <String>[
      form,
      if (form != 'few') 'few',
      if (form != 'many') 'many',
    ];
    for (final f in forms) {
      final hit = _map['$key.$f'];
      if (hit != null) return d(hit.replaceAll('{n}', '$v'));
    }
    for (final f in forms) {
      final hit = baseStrings[code]?['$key.$f'];
      if (hit != null) return d(hit.replaceAll('{n}', '$v'));
    }
    final bare = _map[key] ?? baseStrings[code]?[key] ?? key;
    return d(bare.replaceAll('{n}', '$v'));
  }

  /// Latin digits in every language, and a number run kept in written order
  /// inside an Arabic sentence.
  String d(String value) {
    final latin = latinDigits(value);
    return code == 'ar' ? bidiNumbers(latin) : latin;
  }

  bool get isArabic => code == 'ar';
}

/// Wraps a value in Unicode isolates so a run in the other direction keeps its
/// own order inside a sentence of the opposite direction.
String bidiIsolated(String text) {
  if (text.isEmpty) return text;
  return '\u2068$text\u2069';
}

final RegExp _numberRun = RegExp(r'\d+(?:[.,:/-]\d+)+');

String bidiNumbers(String text) {
  if (text.isEmpty) return text;
  return text.replaceAllMapped(_numberRun, (m) => '\u2066${m[0]}\u2069');
}

const List<String> arabicIndicDigits = [
  '\u0660',
  '\u0661',
  '\u0662',
  '\u0663',
  '\u0664',
  '\u0665',
  '\u0666',
  '\u0667',
  '\u0668',
  '\u0669',
];

String latinDigits(String text) {
  if (text.isEmpty) return text;
  final buffer = StringBuffer();
  for (var i = 0; i < text.length; i++) {
    final char = text[i];
    final idx = arabicIndicDigits.indexOf(char);
    if (idx >= 0) {
      buffer.write('$idx');
    } else if (char == '\u066B') {
      buffer.write('.');
    } else if (char == '\u066C') {
      buffer.write(',');
    } else {
      buffer.write(char);
    }
  }
  return buffer.toString();
}

/// The chrome every app in the family shares. An app's own spec adds the
/// lines that belong to it and may override any of these.
const Map<String, Map<String, String>> baseStrings = {
  'en': {
    'tabHome': 'Home',
    'tabRecords': 'Records',
    'tabLibrary': 'Library',
    'tabTools': 'Tools',
    'tabSettings': 'Settings',
    'introSkip': 'Skip',
    'introNext': 'Next',
    'introStart': 'Start',
    'homeThisMonth': 'This month',
    'homeUpcoming': 'Coming up',
    'homeToday': 'Today',
    'exampleBanner': 'These are example records, not yours. Nothing is saved until you add your own.',
    'exportTitle': 'Export',
    'exportBody':
        'One file with everything you recorded. CSV opens in a spreadsheet; PDF is the one you print.',
    'exampleClear': 'Clear examples',
    'exampleRecords': 'Example records',
    'homeRecent': 'Recent',
    'homeSeeAll': 'See all',
    'homeProgress': 'Your checklist',
    'homeTasksDone': '{done} of {total} done',
    'homeEmptyTitle': 'Nothing logged yet',
    'homeEmptyBody': 'Add your first record and this page fills itself in.',
    'homeAdd': 'Add',
    'searchHint': 'Search',
    'filterAll': 'All',
    'noRecordsTitle': 'No records',
    'noRecordsBody': 'Records you add are kept on this phone and work offline.',
    'recordsCount.zero': 'No records yet',
    'recordsCount.one': '{n} record',
    'recordsCount.two': '{n} records',
    'recordsCount.few': '{n} records',
    'recordsCount.many': '{n} records',
    'sourcesCount.one': '{n} source',
    'sourcesCount.two': '{n} sources',
    'sourcesCount.few': '{n} sources',
    'sourcesCount.many': '{n} sources',
    'sourcesCount.zero': 'no sources',
    'daysUntil.zero': 'no days',
    'daysUntil.one': '1 day',
    'daysUntil.two': '2 days',
    'daysUntil.few': '{n} days',
    'daysUntil.many': '{n} days',
    'topicsLeft.zero': 'no topics left',
    'topicsLeft.one': '1 topic left',
    'topicsLeft.two': '{n} topics left',
    'topicsLeft.few': '{n} topics left',
    'topicsLeft.many': '{n} topics left',
    'topicsCount.zero': 'no topics',
    'topicsCount.one': '1 topic',
    'topicsCount.two': '{n} topics',
    'topicsCount.few': '{n} topics',
    'topicsCount.many': '{n} topics',
    'sessionsPerDay.zero': 'no sessions a day',
    'sessionsPerDay.one': '1 session/day',
    'sessionsPerDay.two': '{n} sessions/day',
    'sessionsPerDay.few': '{n} sessions/day',
    'sessionsPerDay.many': '{n} sessions/day',
    'cardsCount.zero': 'no cards',
    'cardsCount.one': '1 card',
    'cardsCount.two': '{n} cards',
    'cardsCount.few': '{n} cards',
    'cardsCount.many': '{n} cards',
    'everyDays.two': 'a session every 2 days',
    'everyDays.few': 'a session every {n} days',
    'everyDays.many': 'a session every {n} days',
    'registerMissing.zero': "Start today's register",
    'registerMissing.one': "Start today's register (1 not on it)",
    'registerMissing.two': "Start today's register ({n} not on it)",
    'registerMissing.few': "Start today's register ({n} not on it)",
    'registerMissing.many': "Start today's register ({n} not on it)",
    'nearestSession': '{topics} · {days} to the nearest session',
    'hoursDays': '{h} h · {days}',
    'hoursAcrossTopics': '{h} h across {topics} · {each} h each',
    'addRecord': 'Add',
    'editRecord': 'Edit',
    'save': 'Save',
    'cancel': 'Cancel',
    'delete': 'Delete',
    'deleteTitle': 'Delete this record?',
    'deleteBody': 'It is removed from this phone. This cannot be undone.',
    'requiredField': 'This field is required',
    'pickDate': 'Pick a date',
    'optional': 'Optional',
    'choosePhoto': 'Add a photo',
    'removePhoto': 'Remove photo',
    'exported': 'Saved',
    'exportFailed': 'Could not save the file',
    'chapters': 'Chapters',
    'itemsCount.zero': 'No items yet',
    'itemsCount.one': '{n} item',
    'itemsCount.two': '{n} items',
    'itemsCount.few': '{n} items',
    'itemsCount.many': '{n} items',
    'tasksDone': '{done} of {steps}',
    // Two measures, two names. The entries are what the section holds; the
    // steps are the checklist inside it, and one entry can carry three steps.
    'entriesCount.one': '{n} entry',
    'entriesCount.two': '{n} entries',
    'entriesCount.few': '{n} entries',
    'entriesCount.many': '{n} entries',
    'stepsCount.one': '{n} step',
    'stepsCount.two': '{n} steps',
    'stepsCount.few': '{n} steps',
    'stepsCount.many': '{n} steps',
    'markAll': 'Mark all done',
    'resetProgress': 'Clear progress',
    'calculate': 'Calculate',
    'reset': 'Reset',
    'result': 'Result',
    'inputsMissing': 'Fill the fields to see a result',
    'language': 'Language',
    'languageSystem': 'Phone language',
    'currency': 'Currency',
    'dataTitle': 'Your data',
    'exportCsv': 'Export CSV',
    'exportPdf': 'Export PDF',
    'backup': 'Save a backup',
    'restore': 'Restore a backup',
    'restoreHint': 'Paste a backup you saved earlier.',
    'restoreDone': 'Backup restored',
    'restoreFailed': 'That backup could not be read',
    'aboutTitle': 'About',
    'privacyTitle': 'Privacy',
    'privacyBody':
        'Everything you enter stays on this phone. No account, no sign-in, no analytics, no server. Ads are served by Google and are off if you unlock Pro.',
    'version': 'Version',
    'packageLabel': 'Package',
    // One sentence, in the place a student looks when something surprises
    // them. Not under every reference: a note that shows on 99% of the output
    // is noise, not honesty.
    'aboutJournals':
        'AMA and Vancouver print the standard abbreviation for the journals the app knows, and the journal name as you typed it for the rest.',

    'restorePurchases': 'Restore purchases',
    'proTitle': 'Unlock everything',
    'proBody': 'Weekly, monthly, yearly, or one lifetime payment. Pro removes ads and the source limit.',
    'proCta': 'Unlock',
    'proRestore': 'I already paid',
    'proUnavailable': 'The store is not reachable right now',
    'proThanks': 'Unlocked. Thank you.',
    'proActive': 'Unlocked',
    'freeLimitTitle': 'Free limit reached',
    'freeLimitBody.one':
        'The free version keeps {n} record. Unlock Pro for unlimited records, PDF export and no ads.',
    'freeLimitBody.two':
        'The free version keeps {n} records. Unlock Pro for unlimited records, PDF export and no ads.',
    'freeLimitBody.few':
        'The free version keeps {n} records. Unlock Pro for unlimited records, PDF export and no ads.',
    'freeLimitBody.many':
        'The free version keeps {n} records. Unlock Pro for unlimited records, PDF export and no ads.',
    'unlockPro': 'Unlock Pro',
    'adsOff': 'No ads',
    'notNow': 'Not now',
    'exitAgain': 'Press back again to exit',
    'discountTitle': 'Special offer',
    'discountBody': 'A lower price for Pro, for a short time.',
    'watchVideo': 'Watch a video: +5 sources',
    'watchVideoBody': 'Free now: 15 sources. Watch a short video to add 5 more.',
    'rewardThanks': 'Added 5 sources. Thank you.',
    'rewardFailed': 'The video is not ready. Try again in a moment.',
    'emailSupport': 'Email support',
    'whatsapp': 'WhatsApp',
    'privacyPolicy': 'Privacy policy',
    'termsOfUse': 'Terms of use',
    'rateApp': 'Rate the app',
    'yes': 'Yes',
    'no': 'No',
    'close': 'Close',
    'done': 'Done',
    'today': 'Today',
    'tomorrow': 'Tomorrow',
    'overdue': 'Overdue',
    'dueIn.one': 'In {n} day',
    'dueIn.two': 'In {n} days',
    'dueIn.few': 'In {n} days',
    'dueIn.many': 'In {n} days',
    'days': 'days',
    'none': 'None',
    'total': 'Total',
    'average': 'Average',
    'count': 'Count',
    'month': 'Month',
    'year': 'Year',
    'thisYear': 'This year',
    'notes': 'Notes',
    'of': 'of',
    'seeAll': 'See all',
    'saved': 'Saved',
    'deleted': 'Deleted',
    'undo': 'Undo',
    'error': 'Something went wrong',
    'sum': 'Sum',
    'allTime': 'All time',
    'last30': 'Last 30 days',
    'searchEmpty': 'Nothing matches that search',
    'addFirst': 'Add the first one',
    'open': 'Open',
    'more': 'More',
    'edit': 'Edit',
    'share': 'Share',
    'items': 'items',
    'progress': 'Progress',
    'reference': 'Reference',
    'sourceLabel': 'Source',
    'copyReference': 'Copy the reference',
    'copyInText': 'Copy in-text',
    'copyList': 'Copy the list',
    'copiedReference': 'Reference copied',
    'copiedInText': 'In-text citation copied',
    'inTextParenthetical': 'In brackets',
    'inTextNarrative': 'In the sentence',
    'chicagoNoteLabel': 'The note',
    // AMA's in-text form is a raised number, so the label must not say
    // "in brackets": a student reading it would put the number in the wrong
    // place and never know why the mark came back.
    'inTextRaised': 'In the text, raised',
    'inLibrary': 'Open the library',
    'yourRecords': 'Your records',
    'homeThisWeek': 'This week',
    'byGroup': 'By group',
    'toolsTitle': 'Calculators',
    'toolsIntro': 'Every figure is computed on this phone from what you type.',
    'libraryIntro': 'Reference material, checklists and templates, kept offline.',
    'storedOnPhone': 'Kept on this phone only. No account, no upload.',
    'proBenefit1': 'Unlimited records',
    'proBenefit2': 'PDF and CSV export',
    'proBenefit3': 'No ads',
    'intro1Title': 'Everything in one place',
    'intro1Body': 'A record takes fifteen seconds to add and works with no connection.',
    'intro2Title': 'Know what is coming',
    'intro2Body': 'Dates, totals and reminders are worked out for you as you add records.',
    'intro3Title': 'A library that stays useful',
    'intro3Body': 'Checklists and guides written for the job, in Arabic and English.',

  },
  'ar': {
    'tabHome': 'الرئيسية',
    'tabRecords': 'السجلات',
    'tabLibrary': 'المكتبة',
    'tabTools': 'الأدوات',
    'tabSettings': 'الإعدادات',
    'introSkip': 'تخطي',
    'introNext': 'التالي',
    'introStart': 'ابدأ',
    'homeThisMonth': 'هذا الشهر',
    'homeUpcoming': 'القادم',
    'homeToday': 'اليوم',
    'exampleBanner': 'هذه سجلات مثال، ليست سجلاتك. لا يُحفظ شيء حتى تضيف سجلاتك.',
    'exportTitle': 'تصدير',
    'exportBody':
        'ملف واحد فيه كل ما سجّلته. CSV يفتح في جدول، وPDF هو ما تطبعه.',
    'exampleClear': 'امسح الأمثلة',
    'exampleRecords': 'سجلات مثال',
    'homeRecent': 'الأحدث',
    'homeSeeAll': 'الكل',
    'homeProgress': 'قائمتك',
    'homeTasksDone': '{done} من {total} مكتمل',
    'homeEmptyTitle': 'لا يوجد شيء بعد',
    'homeEmptyBody': 'أضف أول سجل وستمتلئ هذه الصفحة تلقائياً.',
    'homeAdd': 'إضافة',
    'searchHint': 'بحث',
    'filterAll': 'الكل',
    'noRecordsTitle': 'لا توجد سجلات',
    'noRecordsBody': 'السجلات التي تضيفها تبقى على هذا الهاتف وتعمل دون إنترنت.',
    'recordsCount.zero': 'لا توجد سجلات بعد',
    'recordsCount.one': 'سجل واحد',
    'recordsCount.two': 'سجلان',
    'recordsCount.few': '{n} سجلات',
    'recordsCount.many': '{n} سجلاً',
    'sourcesCount.one': 'مصدر واحد',
    'sourcesCount.two': 'مصدران',
    'sourcesCount.few': '{n} مصادر',
    'sourcesCount.many': '{n} مصدراً',
    'sourcesCount.zero': 'لا مصادر',
    'daysUntil.zero': 'لا أيام',
    'daysUntil.one': 'يوم واحد',
    'daysUntil.two': 'يومان',
    'daysUntil.few': '{n} أيام',
    'daysUntil.many': '{n} يوماً',
    'topicsLeft.zero': 'لا مواضيع متبقية',
    'topicsLeft.one': 'موضوع واحد متبقٍ',
    'topicsLeft.two': 'موضوعان متبقيان',
    'topicsLeft.few': '{n} مواضيع متبقية',
    'topicsLeft.many': '{n} موضوعاً متبقياً',
    'topicsCount.zero': 'لا مواضيع',
    'topicsCount.one': 'موضوع واحد',
    'topicsCount.two': 'موضوعان',
    'topicsCount.few': '{n} مواضيع',
    'topicsCount.many': '{n} موضوعاً',
    'sessionsPerDay.zero': 'لا جلسات في اليوم',
    'sessionsPerDay.one': 'جلسة واحدة/يوم',
    'sessionsPerDay.two': 'جلستان/يوم',
    'sessionsPerDay.few': '{n} جلسات/يوم',
    'sessionsPerDay.many': '{n} جلسة/يوم',
    'cardsCount.zero': 'لا بطاقات',
    'cardsCount.one': 'بطاقة واحدة',
    'cardsCount.two': 'بطاقتان',
    'cardsCount.few': '{n} بطاقات',
    'cardsCount.many': '{n} بطاقة',
    'everyDays.two': 'جلسة كل يومين',
    'everyDays.few': 'جلسة كل {n} أيام',
    'everyDays.many': 'جلسة كل {n} يوماً',
    'registerMissing.zero': 'ابدأ سجل اليوم',
    'registerMissing.one': 'ابدأ سجل اليوم (غائب واحد عن السجل)',
    'registerMissing.two': 'ابدأ سجل اليوم (غائبان عن السجل)',
    'registerMissing.few': 'ابدأ سجل اليوم ({n} غائبين عن السجل)',
    'registerMissing.many': 'ابدأ سجل اليوم ({n} غائباً عن السجل)',
    'nearestSession': '{topics} · {days} حتى أقرب جلسة',
    'hoursDays': '{h} ساعة · {days}',
    'hoursAcrossTopics': '{h} ساعة على {topics} · {each} ساعة لكل موضوع',
    'addRecord': 'إضافة',
    'editRecord': 'تعديل',
    'save': 'حفظ',
    'cancel': 'إلغاء',
    'delete': 'حذف',
    'deleteTitle': 'حذف هذا السجل؟',
    'deleteBody': 'سيُحذف من هذا الهاتف، ولا يمكن التراجع.',
    'requiredField': 'هذا الحقل مطلوب',
    'pickDate': 'اختر تاريخاً',
    'optional': 'اختياري',
    'choosePhoto': 'إضافة صورة',
    'removePhoto': 'إزالة الصورة',
    'exported': 'تم الحفظ',
    'exportFailed': 'تعذر حفظ الملف',
    'chapters': 'الفصول',
    'itemsCount.zero': 'لا توجد عناصر بعد',
    'itemsCount.one': 'عنصر واحد',
    'itemsCount.two': 'عنصران',
    'itemsCount.few': '{n} عناصر',
    'itemsCount.many': '{n} عنصراً',
    'tasksDone': '{done} من {steps}',
    'entriesCount.one': 'مدخل واحد',
    'entriesCount.two': 'مدخلان',
    'entriesCount.few': '{n} مداخل',
    'entriesCount.many': '{n} مدخلاً',
    'stepsCount.one': 'خطوة واحدة',
    'stepsCount.two': 'خطوتان',
    'stepsCount.few': '{n} خطوات',
    'stepsCount.many': '{n} خطوةً',
    'markAll': 'تحديد الكل',
    'resetProgress': 'مسح التقدم',
    'calculate': 'احسب',
    'reset': 'إعادة',
    'result': 'النتيجة',
    'inputsMissing': 'أكمل الحقول لعرض النتيجة',
    'language': 'اللغة',
    'languageSystem': 'لغة الهاتف',
    'currency': 'العملة',
    'dataTitle': 'بياناتك',
    'exportCsv': 'تصدير CSV',
    'exportPdf': 'تصدير PDF',
    'backup': 'حفظ نسخة احتياطية',
    'restore': 'استعادة نسخة',
    'restoreHint': 'الصق نسخة احتياطية حفظتها سابقاً.',
    'restoreDone': 'تمت الاستعادة',
    'restoreFailed': 'تعذر قراءة هذه النسخة',
    'aboutTitle': 'عن التطبيق',
    'privacyTitle': 'الخصوصية',
    'privacyBody':
        'كل ما تدخله يبقى على هذا الهاتف. لا حساب، ولا تسجيل دخول، ولا تحليلات، ولا خادم. الإعلانات من Google وتُطفأ عند فتح النسخة الكاملة.',
    'version': 'الإصدار',
    'packageLabel': 'الحزمة',
    'aboutJournals':
        'AMA وفانكوفر تكتبان الاختصار المعتمد للدوريات التي يعرفها التطبيق، واسم الدورية كما كتبته لما عداها.',

    'restorePurchases': 'استعادة المشتريات',
    'proTitle': 'افتح كل شيء',
    'proBody': 'أسبوعي أو شهري أو سنوي أو دفعة واحدة مدى الحياة. نسخة Pro تزيل الإعلانات وحد المصادر.',
    'proCta': 'افتح',
    'proRestore': 'دفعت سابقاً',
    'proUnavailable': 'المتجر غير متاح الآن',
    'proThanks': 'تم الفتح. شكراً لك.',
    'proActive': 'مفتوح',
    'freeLimitTitle': 'بلغت حد النسخة المجانية',
    'freeLimitBody.one':
        'النسخة المجانية تحفظ سجلاً واحداً. افتح النسخة الكاملة لسجلات بلا حد، وتصدير PDF، وبلا إعلانات.',
    'freeLimitBody.two':
        'النسخة المجانية تحفظ سجلين. افتح النسخة الكاملة لسجلات بلا حد، وتصدير PDF، وبلا إعلانات.',
    'freeLimitBody.few':
        'النسخة المجانية تحفظ {n} سجلات. افتح النسخة الكاملة لسجلات بلا حد، وتصدير PDF، وبلا إعلانات.',
    'freeLimitBody.many':
        'النسخة المجانية تحفظ {n} سجلاً. افتح النسخة الكاملة لسجلات بلا حد، وتصدير PDF، وبلا إعلانات.',
    'unlockPro': 'افتح النسخة الكاملة',
    'adsOff': 'بلا إعلانات',
    'notNow': 'ليس الآن',
    'exitAgain': 'اضغط مرة ثانية للخروج',
    'discountTitle': 'عرض خاص',
    'discountBody': 'سعر أقل للنسخة الكاملة، لفترة قصيرة.',
    'watchVideo': 'شاهد فيديو: +5 مصادر',
    'watchVideoBody': 'المجاني الآن: 15 مصدراً. شاهد فيديو قصيراً لإضافة 5 مصادر.',
    'rewardThanks': 'أضفنا 5 مصادر. شكراً لك.',
    'rewardFailed': 'الفيديو غير جاهز الآن. حاول بعد قليل.',
    'emailSupport': 'مراسلة الدعم بالبريد',
    'whatsapp': 'واتساب',
    'privacyPolicy': 'سياسة الخصوصية',
    'termsOfUse': 'شروط الاستخدام',
    'rateApp': 'قيّم التطبيق',
    'yes': 'نعم',
    'no': 'لا',
    'close': 'إغلاق',
    'done': 'تم',
    'today': 'اليوم',
    'tomorrow': 'غداً',
    'overdue': 'متأخر',
    'dueIn.one': 'بعد يوم واحد',
    'dueIn.two': 'بعد يومين',
    'dueIn.few': 'بعد {n} أيام',
    'dueIn.many': 'بعد {n} يوماً',
    'days': 'يوم',
    'none': 'لا شيء',
    'total': 'الإجمالي',
    'average': 'المتوسط',
    'count': 'العدد',
    'month': 'شهر',
    'year': 'سنة',
    'thisYear': 'هذه السنة',
    'notes': 'ملاحظات',
    'of': 'من',
    'seeAll': 'عرض الكل',
    'saved': 'تم الحفظ',
    'deleted': 'تم الحذف',
    'undo': 'تراجع',
    'error': 'حدث خطأ',
    'sum': 'المجموع',
    'allTime': 'كل الوقت',
    'last30': 'آخر 30 يوماً',
    'searchEmpty': 'لا شيء يطابق هذا البحث',
    'addFirst': 'أضف الأول',
    'open': 'فتح',
    'more': 'المزيد',
    'edit': 'تعديل',
    'share': 'مشاركة',
    'items': 'عناصر',
    'progress': 'التقدم',
    'reference': 'مرجع',
    'sourceLabel': 'المصدر',
    'copyReference': 'انسخ المرجع',
    'copyInText': 'انسخ استشهاد المتن',
    'copyList': 'انسخ القائمة',
    'copiedReference': 'نُسخ المرجع',
    'copiedInText': 'نُسخ استشهاد المتن',
    'inTextParenthetical': 'بين قوسين',
    'inTextNarrative': 'داخل الجملة',
    'chicagoNoteLabel': 'الحاشية',
    'inTextRaised': 'في المتن، رقم مرتفع',
    'inLibrary': 'افتح المكتبة',
    'yourRecords': 'سجلاتك',
    'homeThisWeek': 'هذا الأسبوع',
    'byGroup': 'حسب المجموعة',
    'toolsTitle': 'الحاسبات',
    'toolsIntro': 'كل رقم يُحسب على هذا الهاتف مما تكتبه.',
    'libraryIntro': 'مواد مرجعية وقوائم وقوالب تعمل دون إنترنت.',
    'storedOnPhone': 'محفوظ على هذا الهاتف فقط. بلا حساب وبلا رفع.',
    'proBenefit1': 'سجلات بلا حد',
    'proBenefit2': 'تصدير PDF وCSV',
    'proBenefit3': 'بلا إعلانات',
    'intro1Title': 'كل شيء في مكان واحد',
    'intro1Body': 'إضافة السجل تستغرق خمس عشرة ثانية وتعمل بلا اتصال.',
    'intro2Title': 'اعرف ما هو قادم',
    'intro2Body': 'التواريخ والمجاميع والتذكيرات تُحسب لك وأنت تضيف السجلات.',
    'intro3Title': 'مكتبة تبقى مفيدة',
    'intro3Body': 'قوائم وأدلة مكتوبة للعمل نفسه، بالعربية والإنجليزية.',

  },
};


/// The noun alone, for a phrase that already carries its own number: "3 جلسات
/// في اليوم", "9 من 36 خطوة". Arabic agrees with the number and the rule is not
/// the English one - 1 takes the singular, 2 the dual, 3 to 10 the plural, 11
/// and up the singular again - so a phrase built by concatenation is wrong for
/// some number. After من the dual is genitive, so the caller passes جلستان only
/// where the number is not preceded by a preposition.
String arUnit(
  int n, {
  required String one,
  required String two,
  required String few,
  required String many,
}) {
  final count = n.abs();
  if (count == 1) return one;
  if (count == 2) return two;
  if (count >= 3 && count <= 10) return few;
  return many;
}

String countedNoun(bool arabic, String key, int n) =>
    (arabic ? _baseAr : _baseEn).tn(key, n);

final L _baseEn = L('en', baseStrings['en']!);
final L _baseAr = L('ar', baseStrings['ar']!);
