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
