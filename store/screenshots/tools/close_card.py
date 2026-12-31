# -*- coding: utf-8 -*-
"""Close a frame's phone card at its content instead of padding it to a bottom line.

The Citation Builder Play set draws every card down to one bottom row (1877), so
the set reads as one design. A screen whose content stops well above that row -
the editor's first step ends at the privacy line - then ships a card whose lower
third is empty paper. The card follows the content here: its bottom edge moves
up to just under the last line, and the canvas shows below it.

Nothing is redrawn by hand. The card's bottom edge is the composer's own edge,
taken from the frame itself and moved up: the band that holds the rounded
corners, the 1 px light outline and the dark rim under it is copied to the new
bottom, and only the canvas pixels inside that band are recomputed from the
frame's own gradient. So the new edge is the edge this frame already had, at a
different row, not a drawing of it.

    python3 close_card.py --frame ../google-play/en/04.png --bottom 1371 --out /tmp/04.png
    python3 close_card.py --frame ../app-store/en/04.png --bottom 2037 --profile apple --out /tmp/a04.png
    python3 close_card.py --frame ../google-play/en/04.png --verify

`--bottom` is the last row of the card's own paper; the outline sits one row
below it. An `--out` different from `--frame` never touches the file it read.
"""
import argparse
import os

import numpy as np
from PIL import Image

# Measured on the composed frames of this set, not chosen. Each profile is the
# card rectangle and corner radius of that canvas, read off the frames: the Play
# card sits at x 75..1004 from row 288 with a 30 px corner and a 1 px light
# outline; the Apple card at x 90..1229 from row 430 with a 40 px corner and no
# outline. `band` is how far above the bottom row the edge treatment reaches.
PROFILES = {
    "play":  dict(x0=75, x1=1004, top=288, radius=30),
    "apple": dict(x0=90, x1=1229, top=430, radius=40),
}
BELOW = 5
BG_TOL = 3   # how close to the frame's own gradient a pixel must be to be canvas
LIGHT = 200  # a card row is light; the canvas under it is dark navy


def background(a):
    """The canvas gradient, read off a column the card never covers.

    The canvas is a pure vertical gradient in this set: the pixel at x=2 equals
    the pixel at the opposite edge on every row, so one column carries the whole
    background and nothing has to be modelled or interpolated.
    """
    bg = a[:, 2, :]
    if not np.array_equal(bg, a[:, -3, :]):
        raise SystemExit("canvas is not a vertical gradient: x=2 and x=-3 differ")
    return bg


def card_edge(a, card):
    """The row the card's edge sits on: its last light row."""
    rows = np.where(a[:, card["x0"] + 50:card["x1"] - 50].mean(axis=(1, 2)) > LIGHT)[0]
    return int(rows.max())


def close(frame_path, new_paper_bottom, out_path, profile="play"):
    card = PROFILES[profile]
    CARD_X0, CARD_X1, CARD_TOP, RADIUS = card["x0"], card["x1"], card["top"], card["radius"]
    a = np.asarray(Image.open(frame_path).convert("RGB")).astype(np.float64)
    h, w, _ = a.shape
    bg = background(a)
    old_edge = card_edge(a, card)
    new_edge = new_paper_bottom + 1

    if not (CARD_TOP + RADIUS + BELOW < new_edge < old_edge):
        raise SystemExit("bottom %d is not between the card top and its current edge (%d)"
                         % (new_paper_bottom, old_edge - 1))

    # The rows between the new edge and the old one are blank paper in the frame;
    # a frame whose text or control reaches this row is refused rather than
    # trimmed, because trimming content is the defect this tool exists to undo.
    check = a[new_paper_bottom - RADIUS - BELOW:new_paper_bottom, CARD_X0 + RADIUS + 6:CARD_X1 - RADIUS - 6]
    ink = (check.mean(axis=2) < 205).mean(axis=1)
    if ink.max() > 0.0015:
        row = new_paper_bottom - RADIUS - BELOW + int(np.argmax(ink > 0.0015))
        raise SystemExit("row %d carries ink: the card cannot be closed here" % row)

    out = a.copy()
    shift = old_edge - new_edge

    # 1. canvas below the new edge, then the composer's own edge band on top.
    y0, y1 = old_edge - RADIUS - 2, old_edge + BELOW + 1
    out[y0 - shift:] = bg[y0 - shift:][:, None, :]
    band = a[y0:y1, CARD_X0 - 4:CARD_X1 + 5].copy()
    band_bg = bg[y0:y1]
    dst_bg = bg[y0 - shift:y1 - shift]
    # 2. inside the band, a pixel that was canvas is canvas at its new row: the
    #    gradient moved with it, everything else (paper, outline, rim) is art.
    near_bg = (np.abs(band - band_bg[:, None, :]).max(axis=2) <= BG_TOL)
    band[near_bg] = np.repeat(dst_bg[:, None, :], band.shape[1], axis=1)[near_bg]
    out[y0 - shift:y1 - shift, CARD_X0 - 4:CARD_X1 + 5] = band

    out = np.clip(out + 0.5, 0, 255).astype(np.uint8)
    Image.fromarray(out).save(out_path, optimize=True)
    return out


def verify(frame_path, reference=None, profile="play"):
    card = PROFILES[profile]
    CARD_X0, CARD_X1, RADIUS = card["x0"], card["x1"], card["radius"]
    """Check the band this tool moves is the composer's edge and not a copy of content.

    It reports the frame's own edge row, then, when a reference frame is given,
    the largest difference between the two frames' edge bands with the canvas
    pixels excluded. Two frames in one set are drawn by one composer, so their
    bands should agree everywhere except the canvas under them.
    """
    a = np.asarray(Image.open(frame_path).convert("RGB")).astype(np.int16)
    edge = card_edge(a.astype(np.float64), card)
    print("frame        ", os.path.basename(frame_path), "edge row", edge,
          "paper ends", edge - 1)
    if not reference:
        return
    b = np.asarray(Image.open(reference).convert("RGB")).astype(np.int16)
    redge = card_edge(b.astype(np.float64), card)
    y0, y1 = edge - RADIUS - 2, edge + BELOW + 1
    ry0 = redge - RADIUS - 2
    band = a[y0:y1, CARD_X0 - 4:CARD_X1 + 5]
    rband = b[ry0:ry0 + (y1 - y0), CARD_X0 - 4:CARD_X1 + 5]
    d = np.abs(band - rband).max(axis=2)
    print("edge vs %-12s (edge %d): max %d, pixels over 6: %d of %d"
          % (os.path.basename(reference), redge, int(d.max()), int((d > 6).sum()), d.size))


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--frame", required=True)
    ap.add_argument("--bottom", type=int)
    ap.add_argument("--out")
    ap.add_argument("--verify", action="store_true")
    ap.add_argument("--reference")
    ap.add_argument("--profile", default="play", choices=sorted(PROFILES))
    args = ap.parse_args()
    if args.verify:
        verify(args.frame, args.reference, args.profile)
    else:
        if args.bottom is None or args.out is None:
            raise SystemExit("--bottom and --out are required to rebuild a frame")
        close(args.frame, args.bottom, args.out, args.profile)
        print("wrote", args.out, "paper bottom", args.bottom)
