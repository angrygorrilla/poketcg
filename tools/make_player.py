#!/usr/bin/env python3
"""Make the page that plays the game in the browser.

    make_player.py original.gbc out_dir normal=modified.gbc roguelike=modified.gbc

Copies docs/play to out_dir, and adds a BPS patch (the differences, never a game) for
each version. The player's own copy of the original is patched on their device.
Each patch is checked to rebuild its version byte for byte.
"""
import hashlib
import os
import shutil
import sys

from make_bps import SUPPORTED_SHA1, create
from make_patcher import apply

PAGE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "docs", "play")


def main():
    if len(sys.argv) < 4:
        sys.exit(__doc__)
    src = open(sys.argv[1], "rb").read()
    out = sys.argv[2]
    if hashlib.sha1(src).hexdigest() != SUPPORTED_SHA1:
        sys.exit("The original is not the unmodified US game.")
    shutil.copytree(PAGE, out, dirs_exist_ok=True)
    for arg in sys.argv[3:]:
        name, path = arg.split("=", 1)
        dst = open(path, "rb").read()
        patch = create(src, dst)
        if apply(src, patch) != dst:
            sys.exit(f"The patch does not rebuild {name}; nothing written for it.")
        with open(os.path.join(out, name + ".bps"), "wb") as f:
            f.write(patch)
        print(f"{name}: {len(patch)} byte patch (sha1 {hashlib.sha1(dst).hexdigest()})")


if __name__ == "__main__":
    main()
