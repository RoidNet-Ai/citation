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

## Card bottoms, Play frame 04

The Play set draws every card to one bottom row, so the set reads as one design.
Frame 04 is the editor's first step, and its content stops at the privacy line:
the card ran 547 rows past the last line, 34% of the card and 28% of the canvas,
as empty paper. The frame follows the content now - the card's paper ends at row
1371, 41 rows under the English line and 37 under the Arabic one, and the canvas
shows below it.

Nothing was redrawn. `tools/close_card.py` moves the composer's own bottom edge
up: it copies the band that holds the rounded corners, the 1 px light outline and
the dark rim, and recomputes only the canvas pixels in it from the frame's own
gradient. Both frames were read at full size after the change, and the band was
checked against frames 04 and 05 of the same set, whose edge bands are identical
pixel for pixel.

| frame | last content row | paper bottom | dead band before | after |
| --- | --- | --- | --- | --- |
| google-play/en/04 | 1330 | 1371 | 547 (34.4% of card) | 41 (2.6%) |
| google-play/ar/04 | 1334 | 1371 | 543 (34.2% of card) | 37 (2.3%) |

The same defect was closed the same way on three more frames, each with its own
measured bottom, and read at full size in both languages after the change:

| frame | last content row | paper bottom | dead band before | after |
| --- | --- | --- | --- | --- |
| google-play/en/05 | 1450 | 1491 | 427 (26.9% of card) | 41 (2.6%) |
| google-play/ar/05 | 1452 | 1493 | 425 (26.7% of card) | 41 (2.6%) |
| app-store/en/04 | 1987 | 2037 | 810 (34.1% of card) | 50 (2.1%) |
| app-store/ar/04 | 1992 | 2042 | 805 (33.9% of card) | 50 (2.1%) |

`close_card.py` carries one profile per canvas: `play` (x 75..1004 from 288, 30 px
corners, 1 px light outline) and `apple` (x 90..1229 from 430, 40 px corners, no
outline). Both were measured on the frames, and each band was checked against
another frame of the same canvas before it was moved.

**The set cannot be rebuilt from this repo.** `set_config.py` declares four
Apple frames and three Play frames, and the tree's `.html` files are from that
build (card top 540, height 1380). The committed frames are ten and eight, with
cards at rows 288-1877 and different captions, and no file in the repo holds
their captions or the composer that drew them. A re-render today would replace
the shipped set with a different one, so it was not run.
