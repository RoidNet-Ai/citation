# How these frames were measured

Captures come from the app's own widget test, `test/store_shots_test.dart`, into
`store/captures`. This set was shot from
**32ce645154a574afb6ad580727a3608f66a6f5e3**, on 954893e.

Apple 6.7in: canvas 1290x2796, card top 660, scale 0.98974.
`bottom = 660 + (capture_row - offset) * 0.98974`, placed inside a gap: a row
where every sampled pixel is the page background.

| # | capture | offset en/ar | bottom en/ar |
|---|---|---|---|
| 01 | tab_home | 434 / 336 | 2692 / 2648 |
| 02 | home_ieee | 375 / 165 | 2648 / 2705 |
| 03 | editor_new | 250 / 245 | 2310 / 2317 |
| 04 | library | 0 / 0 | 2684 / 2482 |

Each frame was rendered and looked at in both languages; each ends in a gap, not
on a card edge.

## Play is missing, and why

This repo's harness shoots one size, the Apple one. There is no 9:16 pass, so
there is no Play capture at this head to build a frame from, and the two Play
frames committed earlier were removed rather than left looking current. Adding
the pass is a harness job before it is a capture job.

A frame is evidence, a layout test is a shape check, and neither substitutes for
the other.

## Re-shot at 6773757, and the name corrected to Eight Styles

All fourteen frames are from 677375793c38be334b758cc6cc365ba1bfacec52, the merge
that carries the Arabic count fix (307c82e) and the capture harness. The Apple
bottoms measured at 954893e were re-checked against the new captures and all four
still land in a band with no card, so they are unchanged.

The Play set is new: a second capture pass at 1170x1640, the viewport that fits
the Play page whole, with captures_dir_play pointing at store/captures_play and
each frame taking the whole screen (card bottom on the page edge, rows 0-1640,
which every one of these three captures ends in blank). Three frames per language.

The set called the app "Citation Builder: Five Styles" in the brand line and in
the first caption, while assets/spec.json says "Citation Builder: Eight Styles"
and the app's own screen shows eight style chips. The set was wrong, not the app:
the brand line is now Eight Styles and the first caption reads "Eight styles, and
the italics where they belong", Arabic «ثمانية أنماط».

## The Play frames, re-cut to keep the floating button off the text

The first Play pass used the three list screens and failed the eye: the app's
floating + button sits over the bottom-right of the list and covered the ends of
three lines of the reference box, and on two screens the box ran on under the
navigation bar.

The set now uses screens the button does not reach, and each frame stops in a band
with no card:
- editor_new: the whole 1640-row capture, a form screen with no floating button.
- library: rows 0-1540, the band after the last chapter card, above the button.
- tab_settings: rows 0-1580, the band above the navigation bar, no button on it.

## One digit system in Arabic

The Arabic style notes carried Arabic-Indic digits («في المتن (سميث، ٢٠٢١)»)
while the reference under them prints Latin digits (2024, 12(3), 45-67), so one
card showed two scripts for one number. The app's references and its
latinDigits() helper are Latin, so the notes now read (سميث، 2021) too. The golden
signature_ar.png was updated with the copy.

## One language inside one citation

The author join used to hardcode the English words: ", and " in a sentence and
"&" in a list, whichever language the names were written in, so the Arabic frame
read «إدريس and رحمن (2024)». The join now follows the script of the names
themselves (lib/data/citation.dart, `_lastJoin`): an Arabic list takes «و», which
attaches to the name it introduces and carries no space of its own, and a Latin
list keeps the word its style asks for. The in-text forms go through the same
punctuation pass as the reference, so a bracket around Arabic authors carries
the Arabic comma: «(إدريس ورحمن، 2024)».

APA keeps its serial comma in Arabic, «إدريس، س.، ورحمن، أ. (2024)» and
«إدريس، س.، رحمن، أ.، وسميث، ج.»; Harvard prints no serial comma in either
language, so its Arabic list is «إدريس، س.، رحمن، أ. وسميث، ج.». English is
unchanged, byte for byte.

## The listing claim counted five

The search graphic claimed "One source, five references" in English and
«مصدر واحد، خمسة مراجع» in Arabic, and the feature promise named five of the
eight styles. The app prints eight, so both now say eight and name all eight.

## A comma takes the script of the words beside it

The Arabic reference was turning every comma in the line, including the ones
inside a run of Latin field labels: IEEE read "vol. 12، no. 3، pp. 45–67، 2024".
A mark now follows its neighbours - the nearest non-space character on either
side - so an Arabic word's own comma turns and a Latin field run keeps ASCII:
"vol. 12, no. 3, pp. 45–67, 2024" inside an Arabic reference. The decision is
made on the whole line and cut back into the spans, because a comma at the edge
of an italic title still has to see the Arabic word on the other side of the
span boundary. English is unchanged.

## A URL is one word

The reference box was breaking a DOI after the slashes, so the frame showed
"https://" at the end of one line and the rest of the link on the next, with the
sentence's full stop inside it. The preview now lays every URL out as a single
box that moves to the next line whole; the full stop stays outside it. The
copied text is untouched - the copy button still copies the plain reference.

## The two listing graphics

The search graphic's card used to open on the app's own title - which the kicker
above it already prints - and ran past the bottom of the canvas, cutting the
copy-in-text button's label. It now opens on the reference box and closes in the
blank band after the in-text rows: rows 1213-2460 for English and 1123-2320 for
Arabic, columns 48-1122, all measured on this app's own captures at 1170 wide
(ink in those rows runs from column 60 to 1109, so the side crop sits just
outside it and the page card's border never shows).

The feature graphic carried a 224-point phone: at that size nothing in it could
be read, and its bottom was cut off by the canvas. It now carries the promise in
type at full width and no phone, which is the honest composition at 1024x500.

## The link is where an APA reference stops

APA 7 prints a DOI or a URL and no full stop after it. The app was adding one,
which put a period to the left of "https" in the Arabic frame - reading as a
typo at frame size - and would have put the same character in a reference the
user pasted into their paper. The period is gone in both languages, and the
copy string and the frame now agree.

## The source caption, and a page range in Arabic

The selector's label was a floating label on a dense field: it landed half in and
half out of the fill, and the fill's own edge ran through the word. It is a line
of its own now, 6 points above the field. The card below it moved down 25 points,
so the two frames of that screen take bottoms 48 canvas pixels lower (Arabic 2696
and 2750, English 2748 and 2693), each in the middle of the gap the card now
leaves.

An en dash is a neutral, so "45–67" in an Arabic reference was laid out as
"67–45" - in the frame and in the reference the user pastes. A range that follows
a number or an Arabic word is isolated so it keeps its written order; a range
inside a Latin field run is left alone, and a DOI never carries an invisible
character inside it.

## The graphics

The search graphic's crop was laid out in the page's direction, so in the RTL pass
the oversized image was right-aligned in its box and the crop slid a whole `left`
across: it opened on column 96 instead of 48 and cut the left of every row. That
is why "5 مصادر" sat on the card's edge with no margin - half of it was outside
the crop. The box and the image are left-to-right now, positioned absolutely, so
neither the direction nor a margin can move them.

The card opens 180px under the headline instead of 560, and the crop runs to the
last row of the capture, so the card fills the canvas from 700 to about 2590.

The feature promise is set per language (58 Latin, 56 Arabic) and balanced, so the
block fills the canvas instead of sitting in its top third. The Arabic preposition
is joined to the first style name with a non-breaking space: a balanced break left
«بـ» alone at the end of a line, and the last line now carries words, not one word
and a stop.

## One product name, one page

The brand line is the app's own name in both graphics and in every frame: the
search graphic upper-cased it while the feature graphic and the app did not, and
a person scrolling the listing saw two products.

The English home screen runs one line longer than the Arabic one, which pushed
the page down 30 points and left the library row under the body's bottom edge -
so the English search graphic showed less of the page than the Arabic one. The
English capture is taken with that page scrolled to the same row, and both
windows now open on 1198 and run to the foot of the capture.
