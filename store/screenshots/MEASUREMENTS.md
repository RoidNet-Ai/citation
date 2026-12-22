# How these frames were measured

Captures come from the app's own widget test, `test/store_shots_test.dart`, into
`store/captures` and `store/captures_play`. This set was shot from
**9bbf8d3**, the head where Chicago 17 and Turabian 9 joined the style names.

`store/screenshots/tools/set_config.py` is the source of truth for the offsets
and bottoms that are rendered; the tables below are generated from it.

Apple 6.7in: canvas 1290x2796, card top 660, scale 0.98974.
`bottom = 660 + (capture_row - offset) * 0.98974`, placed inside a gap: a row
where every sampled pixel is the page background.

| # | capture | offset en/ar | bottom en/ar |
|---|---|---|---|
| 01 | tab_home | 344 / 336 | 2748 / 2696 |
| 02 | home_ieee | 285 / 285 | 2694 / 2631 |
| 03 | editor_new | 190 / 190 | 2470 / 2470 |
| 04 | library | 0 / 0 | 2684 / 2482 |

Play 1080x1920, its own capture pass at 1170x1640:

| # | capture | offset en/ar | bottom en/ar |
|---|---|---|---|
| 01 | editor_new | 0 / 0 | 1920 / 1920 |
| 02 | library | 0 / 0 | 1835 / 1712 |
| 03 | tab_settings | 0 / 0 | 1920 / 1920 |

Each frame was rendered and looked at in both languages; each ends in a gap, not
on a card edge.

## What moved at 9bbf8d3

Two chips gained an edition, so four frames are new pictures: app-store 01 and
02 in both languages, the two that show the style chips. The bands were
re-measured on the new captures and every offset and bottom still falls inside a
gap; the Play frames and both feature graphics came back byte-identical, because
no Play frame shows the chips.
