# -*- coding: utf-8 -*-
"""The Citation Builder store set, frame by frame.

Every frame is a real capture from store/captures, written by the app's own
widget test (test/store_shots_test.dart). Nothing here draws an app screen: if a
capture is missing the frame cannot be built, which is the point.

`offset` moves the capture up inside the card, in capture pixels (the captures
are 1170 wide, three device pixels to the logical point). It is used to drop the
in-card header, which repeats the app name printed above the headline, and to
open a frame on the block the caption is about. Every number below was measured
on this app's own captures, never copied from another app's set.
"""

APP = {
    "name_en": "Citation Builder: Five Styles",
    "name_ar": "منشئ المراجع: خمسة أنماط",
    "palette": dict(primary="#2B3A67", paper="#F7F5F1", accent="#B5651D", ink="#1B1B1F"),
    "motif": "quotes",
    # Captures live here, not in test/goldens: they are store art, not
    # regression goldens.
    "captures_dir": "store/captures",
    "captures_commit": None,
}

# capture, offset (en, ar), caption en, caption ar
APPLE = [
    # 344px = the blank band above the reference card, so the frame opens on
    # the card and the app's own name + tagline are not printed twice.
    ("tab_home", (344, 344), "Five styles, and the italics where they belong",
                             "خمسة أنماط، والمائل في موضعه"),
    ("home_ieee", (344, 344), "The same source in IEEE: volume, issue, pages, DOI",
                              "المصدر نفسه في IEEE: المجلد والعدد والصفحات ومعرّف DOI"),
    ("tab_records", (344, 344), "Every source you cite, in a list you can export",
                                "كل مصدر تستشهد به، في قائمة قابلة للتصدير"),
    ("library", (300, 300), "Nine chapters and 46 steps before you submit",
                            "تسعة فصول و46 خطوة قبل التسليم"),
]

PLAY = APPLE[:4]

SEARCH = {
    "capture": "tab_home",
    "claim_en": "One source, five references",
    "claim_ar": "مصدر واحد، خمسة مراجع",
    "phone_top": 1080,
    "headline_size": 124,
}

FEATURE = {
    "capture": "tab_home",
    "promise_en": "Type the source once. Paste it as APA, MLA, Harvard, Chicago or IEEE.",
    "promise_ar": "اكتب المصدر مرة. الصقه بـ APA أو MLA أو هارفارد أو شيكاغو أو IEEE.",
}
