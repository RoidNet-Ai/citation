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
    "name_en": "Citation Builder: Eight Styles",
    "name_ar": "منشئ المراجع: ثمانية أنماط",
    "palette": dict(primary="#2B3A67", paper="#F7F5F1", accent="#B5651D", ink="#1B1B1F"),
    "motif": "quotes",
    # Captures live here, not in test/goldens: they are store art, not
    # regression goldens.
    "captures_dir": "store/captures",
    "captures_dir_play": "store/captures_play",
    "captures_commit": "9bbf8d3",
    # The card's bottom edge is a profile number (2580 on Apple, 1760 on Play) so
    # every frame in the set lines up; the offset below each screen is solved so
    # the cut still lands in a band with no card pixel and no ink.
    "phone_bottom": True,
}

# capture, offset (en, ar), caption en, caption ar
APPLE = [
    # Offsets put the crop in the blank band above the card, so the app's own
    # name is not printed twice on one frame. Bottoms measured at 954893e:
    # bottom = 660 + (gap_end - offset) * 0.98974, each inside a real gap.
    # The caption line made the card 25 points taller, so the two screens that
    # carry it need their bottoms 48 canvas pixels lower: the gap after the card
    # moved from row 2289 to 2364 in Arabic and from 2439 to 2514 in English, and
    # these bottoms sit in the middle of the new gaps.
    ("tab_home", (344, 336), "Eight styles, and the italics where they belong",
                             "ثمانية أنماط، والمائل في موضعه", None, (2748, 2696)),
    # Both languages open on the same capture row, so the pair shows the same
    # element: the Arabic one used to open 120 rows higher and slice the app's own
    # subtitle, which English never showed.
    ("home_ieee", (285, 285), "The same source in IEEE: volume, issue, pages, DOI",
                              "المصدر نفسه في IEEE: المجلد والعدد والصفحات ومعرّف DOI", None, (2694, 2631)),
    # Opens in the paper band above the identifier field's label, which the old
    # offset cut through, and ends with room under the footer line instead of on
    # the card's bottom edge.
    ("editor_new", (190, 190), "Paste a DOI, and the reference fills itself",
                               "ألصق معرّف DOI فيمتلئ المرجع", None, (2470, 2470)),
    ("library", (0, 0), "Every chapter, and the steps inside it",
                        "كل فصل، والخطوات داخله", None, (2684, 2482)),
]

# Not in the set, and why:
# - `tab_records`: its filter chip row is a horizontal scroll with no trailing
#   space, so the next chip is cut in half at the card's edge. A frame of that
#   screen is a frame of the bug, and at the anchored card height no offset gets
#   past the chips. It carries the export buttons, so the set loses them until
#   the app pads the row's end.
# - `tab_settings`: the export rows are there too, but at the anchored height the
#   two languages cannot open on the same block (English only solves at 202-243,
#   Arabic only at 571-585), and a pair of frames that show different things is
#   worse than a frame that is missing.

# Play frames come from their own capture pass at 1170x1640, the viewport that
# fits the Play page whole: 1640 rows render to 1379px of card, inside the 1405px
# the page has under the card top. bottom 1920 puts the card's bottom on the page
# edge, so the frame is the whole screen including the app's own tab bar, and it
# ends in the blank row band every one of these three captures ends with.
PLAY = [
    # No floating button on this screen: the editor is a form, and the whole
    # 1640-row capture ends in blank rows.
    ("editor_new", (0, 0), "Paste a DOI, and the reference fills itself",
                            "ألصق معرّف DOI فيمتلئ المرجع", None, 1920),
    # The list screens carry a floating + button over the bottom-right corner, so
    # their frames stop above it, in a band with no card: library at row 1540,
    # settings at row 1580.
    # Per language, because the two pages do not put a gap in the same row. The
    # library page has no tab bar to end on - it is a pushed page and its list
    # runs to the viewport edge - so each frame has to stop in a gap between two
    # chapter cards. English has one at capture row 1515-1550 and Arabic at
    # 1377-1412, so the Arabic card is shorter and the frame carries more navy
    # under it. Ending both at the screen's bottom edge cut the third chapter's
    # subtitle in half in Arabic, which is the defect this replaces.
    ("library",    (0, 0), "Every chapter, and the steps inside it",
                            "كل فصل، والخطوات داخله", None, (1835, 1712)),
    # 1920 is the whole screen, tab bar and labels included. At 1869 the frame
    # stopped one row under the three tab icons and cut every label off, which
    # reads as a nav bar with no labels next to the search graphic's labelled
    # one. The app draws the labels; the crop was hiding them.
    ("tab_settings", (0, 0), "Export the list as CSV or PDF, or save a backup",
                             "صدّر القائمة CSV أو PDF، أو احفظ نسخة احتياطية", None, 1920),
]


FEATURE = {
    "capture": "tab_home",
    "promise_en": "Type the source once. Paste it as APA, MLA, Harvard, Chicago, IEEE, AMA, Turabian or Vancouver.",
    # The eight style names stay Latin in both languages: they are proper names
    # a reader has to recognise from their course, and a line that arabises two
    # of them and leaves six Latin is neither language.
    # No preposition is joined to the first style name. «الصقه بـ APA» put the
    # «بـ» at the visual end of a line, after the word it belongs to, and a
    # non-breaking space did not hold it: the break is at a direction change, not
    # at a space. The sentence names the choice in Arabic first and the styles
    # follow it, so the only thing a line can start with is a style name.
    "promise_ar": "اكتب المصدر مرة. الصقه في النمط الذي تحتاجه: APA أو MLA أو Harvard أو Chicago أو IEEE أو AMA أو Turabian أو Vancouver.",
    # Sizes measured on the render, not guessed: the block is centred, so these
    # are the numbers that put its top and its foot within a few pixels of each
    # other, and the Arabic one also breaks so that its last line carries words
    # rather than one word and a stop.
    "size": {"en": 58, "ar": 56},
    "max_width": 880,
}
