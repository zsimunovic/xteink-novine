#!/usr/bin/env python3
"""Sastavi index.lua i lockscreen.lua InkApp aplikacija iz inkapp/src/.

Upotreba:  python3 inkapp/sastavi.py            (sve aplikacije)
           python3 inkapp/sastavi.py kartice    (samo jedna)
Uređaj ne može učitati druge Lua datoteke iz paketa, pa se zajednički dijelovi lijepe na početak.
"""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent
SRC = ROOT / "src"

# aplikacija: (zajednički dijelovi iza common.lua, glavna datoteka, zaključani ekran)
APPS = {
    "novine": ([], "app.lua", "lock.lua"),
    "kartice": (["kartice_common.lua"], "kartice_app.lua", "kartice_lock.lua"),
}


def bundle(extra, main):
    names = ["common.lua"] + extra + [main]
    common = (SRC / "common.lua").read_text(encoding="utf-8")
    parts = [f"-- SASTAVLJENO iz inkapp/src/{', '.join(names)} (sastavi.py) -- mijenjaj te datoteke.\n",
             "local N = (function()\n" + common + "end)()\n\n"]
    for name in extra + [main]:
        parts.append((SRC / name).read_text(encoding="utf-8") + "\n")
    return "".join(parts)


def main():
    names = sys.argv[1:] or list(APPS)
    for name in names:
        extra, app, lock = APPS[name]
        out = ROOT / name
        out.mkdir(exist_ok=True)
        (out / "index.lua").write_text(bundle(extra, app), encoding="utf-8")
        (out / "lockscreen.lua").write_text(bundle(extra, lock), encoding="utf-8")
        print(f"{name}/index.lua, {name}/lockscreen.lua")


if __name__ == "__main__":
    main()
