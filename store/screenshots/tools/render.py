# -*- coding: utf-8 -*-
"""Build the Teacher Kit store set from the app's own captures.

    python3 render.py                # everything, into ./out
    python3 render.py --langs ar     # one language
    python3 render.py --profile play # one store
    python3 render.py --out /tmp/x   # somewhere else

Reads captures from the app's captures_dir (store/captures here) and fonts from <repo>/assets/fonts,
writes the frames into --out. The repo root is found from this file's path
(store/screenshots/tools/render.py -> three levels up), or pass --repo.
"""
import argparse, os, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)

ROOT = None
import set_config as cfg
import canvas2
from framelib import Pal, icon, darken, fonts_css, MOTIFS

CHROME = os.environ.get("CHROME", "google-chrome")


def repo_root(explicit=None):
    if explicit:
        return os.path.abspath(explicit)
    return os.path.abspath(os.path.join(HERE, "..", "..", ".."))


def shot(html, path, size):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    hp = path.replace(".png", ".html")
    with open(hp, "w", encoding="utf-8") as f:
        f.write(html)
    subprocess.run([CHROME, "--headless=new", "--disable-gpu", "--no-sandbox",
                    "--hide-scrollbars", "--force-device-scale-factor=1",
                    "--window-size=%d,%d" % size, "--allow-file-access-from-files",
                    "--virtual-time-budget=1500", "--screenshot=" + path,
                    "file://" + hp], capture_output=True, text=True, timeout=180)
    if not os.path.exists(path):
        raise RuntimeError("render failed: " + path)
    return path


def pal():
    p = cfg.APP["palette"]
    return Pal(p["primary"], p["paper"], p["accent"], ink=p["ink"])


def capture_path(name, lang, profile="apple"):
    """Where the store captures live: the app's own captures dir, never test/goldens.

    Play is a second capture pass at a viewport that fits the Play page whole, so
    it reads its own dir when the set names one.
    """
    d = cfg.APP.get("captures_dir") or os.path.join("test", "goldens")
    if profile == "play":
        d = cfg.APP.get("captures_dir_play") or d
    return os.path.join(ROOT, d, name + ("_ar" if lang == "ar" else "") + ".png")


def frame(shot_cfg, lang, out, profile="apple"):
    capture, offset, cap_en, cap_ar = shot_cfg[:4]
    phone_h = shot_cfg[4] if len(shot_cfg) > 4 else None
    if isinstance(phone_h, (tuple, list)):
        phone_h = phone_h[0] if lang == "en" else phone_h[1]
    # A per-frame bottom, for the one screen whose language cannot reach the
    # set's shared bottom line without cutting a card. The set still ends on one
    # line wherever that is possible; where it is not, the frame ends in paper.
    bottom = shot_cfg[5] if len(shot_cfg) > 5 else None
    if isinstance(bottom, (tuple, list)):
        bottom = bottom[0] if lang == "en" else bottom[1]
    if bottom is None:
        bottom = cfg.APP.get("phone_bottom")
    if isinstance(offset, (tuple, list)):
        offset = offset[0] if lang == "en" else offset[1]
    src = capture_path(capture, lang, profile)
    if not os.path.exists(src):
        raise SystemExit("missing capture: " + src)
    # offset is a row in the capture itself, cropped with PIL before the card is
    # built. Cropping in css px with a negative margin put the cut at a position
    # that depended on the card's scale, so the same number landed inside the
    # app's heading in one language and in the gap above it in the other.
    shift = ""
    if offset:
        from PIL import Image
        cropped = os.path.join(tempfile.gettempdir(),
                               "crop_%s_%s_%d.png" % (capture, lang, offset))
        im = Image.open(src)
        im.crop((0, offset, im.width, im.height)).save(cropped)
        src = cropped
    inner = ("<div style='%sline-height:0'><img src='file://%s' "
             "style='display:block;width:396px'></div>" % (shift, src))
    name = cfg.APP["name_en"] if lang == "en" else cfg.APP["name_ar"]
    caption = cap_en if lang == "en" else cap_ar
    html = canvas2.canvas_html(pal(), lang, name, caption, "", inner,
                               motif=cfg.APP["motif"], profile=profile,
                               phone_h=phone_h,
                               phone_bottom=bottom)
    size = (1080, 1920) if profile == "play" else (1290, 2796)
    return shot(html, out, size)


def graphics(lang, out_dir):
    """The two listing graphics.

    The feature graphic carries the promise in type only. A phone at 224 points
    wide is not a screenshot, it is a smudge with an unreadable card, and a card
    cut off at the bottom of the canvas is a defect the eye catches first; the
    promise reads better at full width than a phone nobody can read.

    The search graphic carries one element of the app: the reference box, opened
    on the box itself rather than on the app's title (the kicker already names
    the app) and closed in the blank band after the in-text rows, so the card
    finishes inside the canvas. Both bounds are capture rows from set_config.
    """
    cap = cfg.FEATURE["capture"] + ("_ar" if lang == "ar" else "")
    src = capture_path(cap, "en")
    p = pal()
    rtl = lang == "ar"
    fam = "'Almarai', sans-serif" if rtl else "'Noto Sans', 'Almarai', sans-serif"
    name = cfg.APP["name_en"] if lang == "en" else cfg.APP["name_ar"]
    promise = cfg.FEATURE["promise_en"] if lang == "en" else cfg.FEATURE["promise_ar"]
    nsize = 28 if len(name) < 30 else 25
    # The promise size is set per language in set_config, measured on the render:
    # one number chosen for the Latin line leaves the Arabic block short and the
    # canvas two thirds empty under it.
    size = cfg.FEATURE["size"][lang]
    html = """<!doctype html><html lang="%s" dir="%s"><head><meta charset="utf-8">
<style>%s
*{margin:0;padding:0;box-sizing:border-box}
body{width:1024px;height:500px;overflow:hidden;font-family:%s}
.g{position:relative;width:1024px;height:500px;overflow:hidden;
  background:linear-gradient(135deg,%s 0%%,%s 72%%,%s 100%%);color:#fff}
.glow{position:absolute;border-radius:50%%;
  background:radial-gradient(circle, rgba(255,255,255,.16) 0%%, rgba(255,255,255,0) 70%%)}
.txt{position:absolute;inset-inline-start:72px;inset-inline-end:72px;top:0;bottom:0;
  display:flex;flex-direction:column;justify-content:center}
.kicker{display:flex;align-items:center;gap:14px;margin-bottom:26px}
.icon{width:48px;height:48px;border-radius:15px;background:rgba(255,255,255,.18);
  display:flex;align-items:center;justify-content:center;flex:0 0 auto}
.name{font-size:%dpx;font-weight:700;letter-spacing:.01em;color:rgba(255,255,255,.95)}
h1{font-size:%dpx;font-weight:800;line-height:1.24;letter-spacing:-.01em;max-width:%dpx;text-wrap:balance}
</style></head><body><div class="g">
<div class="glow" style="width:760px;height:760px;top:-380px;inset-inline-end:-260px"></div>
<div class="glow" style="width:520px;height:520px;bottom:-300px;inset-inline-start:-200px;opacity:.6"></div>
<div class="txt"><div class="kicker"><div class="icon">%s</div>
<span class="name">%s</span></div><h1>%s</h1></div>
</div></body></html>""" % (
        lang, "rtl" if rtl else "ltr", fonts_css(rtl), fam,
        p.primary, p.deep, darken(p.deep, 0.22),
        nsize, size, cfg.FEATURE["max_width"],
        icon(MOTIFS.get(cfg.APP["motif"], "list"), 26, "#fff"), name, promise)
    shot(html, os.path.join(out_dir, lang, "feature.png"), (1024, 500))

    claim = cfg.SEARCH["claim_en"] if lang == "en" else cfg.SEARCH["claim_ar"]
    top, bottom, left, right = cfg.SEARCH["window"][lang]
    # The crop fills the card's width, so the element is as large as the canvas
    # allows and no page border shows at the sides.
    k = 396.0 / (right - left)
    h_css = (bottom - top) * k
    # The image is the whole 1170-wide capture at the crop's own scale, moved up
    # and across inside a box the size of the crop.
    # The box is laid out left-to-right whatever the page direction. Left to the
    # page's own direction, the RTL pass right-aligned the oversized image in the
    # box, which slid the crop a whole `left` across: the Arabic graphic opened
    # on column 96 instead of 48 and cut the left of every row - the "5 مصادر"
    # count came out pressed against the card's edge with no margin because half
    # of it was outside the crop. The position is absolute and the offset is a
    # transform, so neither the direction nor a margin can move it.
    inner = ("<div dir='ltr' style='direction:ltr;position:relative;line-height:0;"
             "overflow:hidden;width:396px;height:%.2fpx'>"
             "<img src='file://%s' style='position:absolute;left:0;top:0;display:block;"
             "width:%.2fpx;transform:translate(-%.2fpx,-%.2fpx)'>"
             "</div>" % (h_css, src, 1170 * k, left * k, top * k))
    scale = canvas2.PROFILES["apple"]["phone_scale"]
    html = canvas2.canvas_html(p, lang, name, claim, "", inner, motif=cfg.APP["motif"],
                               phone_top=cfg.SEARCH["phone_top"],
                               headline_size=cfg.SEARCH["headline_size"],
                               phone_h=int(h_css * scale) + 2,
                               min_h=100)
    shot(html, os.path.join(out_dir, lang, "search.png"), (1290, 2796))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--repo")
    ap.add_argument("--out", default=os.path.join(HERE, "out"))
    ap.add_argument("--langs", default="en,ar")
    ap.add_argument("--profile", default="both", choices=["apple", "play", "both"])
    ap.add_argument("--skip-graphics", action="store_true")
    args = ap.parse_args()
    global ROOT
    root = repo_root(args.repo)
    ROOT = root
    fonts = os.path.join(root, "assets", "fonts", "almarai")
    if os.path.isdir(fonts):
        os.environ["APP_FONT_DIR"] = fonts
    langs = [x for x in args.langs.split(",") if x]
    made = 0
    for lang in langs:
        if args.profile in ("apple", "both"):
            for i, s in enumerate(cfg.APPLE, start=1):
                frame(s, lang, os.path.join(args.out, "app-store", lang, "%02d.png" % i))
                made += 1
        if args.profile in ("play", "both"):
            for i, s in enumerate(cfg.PLAY, start=1):
                frame(s, lang, os.path.join(args.out, "google-play", lang, "%02d.png" % i),
                      profile="play")
                made += 1
        if not args.skip_graphics and args.profile in ("apple", "play", "both"):
            graphics(lang, os.path.join(args.out, "graphics"))
            made += 2
    print("built %d files into %s (captures from %s)" % (made, args.out, cfg.APP["captures_commit"]))

    # A render is not done until the frames are known to be free of the
    # framework's debug banner: a flag in a harness can be dropped again, a pixel
    # check cannot. Non-zero here fails the render.
    import subprocess as _sp, sys as _sys
    _check = os.path.join(os.path.dirname(os.path.abspath(__file__)), "check_frames.py")
    if _sp.call([_sys.executable, _check, args.out]) != 0:
        raise SystemExit("render refused: a frame carries the framework's debug banner")


if __name__ == "__main__":
    main()
