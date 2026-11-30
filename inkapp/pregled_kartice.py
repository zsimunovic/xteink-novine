#!/usr/bin/env python3
"""Približan pregled ekrana Kartica u PNG i ikona. Upotreba: python3 inkapp/pregled_kartice.py [mapa]"""
import sys
from pathlib import Path

from PIL import Image, ImageDraw

import pregled as P
import test_novine as T

ROOT = Path(__file__).resolve().parent


def main():
    out = Path(sys.argv[1] if len(sys.argv) > 1 else ROOT / "pregled")
    out.mkdir(parents=True, exist_ok=True)
    T.Font = P.PFont
    T.APP = ROOT / "kartice"
    T.IZDANJE = (ROOT / "test_kartice.txt").read_text(encoding="utf-8")
    lua, _ = T.make_lua("2026-11-30", {})
    lua.globals().on_load(lua.globals().ctx)
    shots = [P.snap(lua, out / "kartice-1-pocetni.png")]
    T.tap(lua, 240, 465)
    for _ in range(4):                       # do kartice o tokenima (5.)
        T.tap(lua, 240, 300); T.tap(lua, 360, 750)
    shots.append(P.snap(lua, out / "kartice-2-pitanje.png"))
    T.tap(lua, 240, 300)
    shots.append(P.snap(lua, out / "kartice-3-odgovor.png"))
    files = dict(lua.globals().FILES.items())
    lua2, _ = T.make_lua("2026-11-30", files, lock=True)
    lua2.globals().on_load(lua2.globals().ctx)
    shots.append(P.snap(lua2, out / "kartice-4-zakljucani.png"))
    icon(ROOT / "kartice" / "icon.png")
    for s in shots:
        print(s)


def icon(path):
    img = Image.new("1", (96, 96), 1)
    d = ImageDraw.Draw(img)
    d.rectangle([24, 10, 84, 62], outline=0, width=4)        # stražnja kartica
    d.rectangle([12, 30, 72, 86], fill=1, outline=0, width=4)  # prednja kartica
    d.line([22, 46, 62, 46], fill=0, width=4)
    d.line([22, 58, 52, 58], fill=0, width=4)
    d.line([22, 70, 58, 70], fill=0, width=4)
    img.save(path)


if __name__ == "__main__":
    main()
