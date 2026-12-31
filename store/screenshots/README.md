
## This set cannot be rebuilt from this repo

`tools/set_config.py` declares four Apple frames and three Play frames, and the
`.html` files beside the frames are from that build (card top 540, height 1380).
The committed set is ten and eight, its cards sit at rows 288-1877, and the
captions on those frames appear nowhere in the repository. The composer that
drew them is not here either.

So `render.py` does not reproduce this set, it replaces it with a different one.
Nothing should re-render these frames until the config and the composer are put
back; the frames can still be closed, re-cut or replaced one at a time with
`tools/close_card.py`, which works on the frame itself. The repo's own
`check_frames.py` says the same thing in one line: "declares 4 frames, holds 10".
