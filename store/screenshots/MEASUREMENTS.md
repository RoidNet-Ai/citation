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
