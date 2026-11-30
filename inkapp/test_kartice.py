#!/usr/bin/env python3
"""Testovi za InkApp "Kartice" (Lua 5.4 preko lupa, lažni uređaj iz test_novine.py).

Upotreba:  pip install lupa && python3 inkapp/test_kartice.py
"""
import sys
from pathlib import Path

import test_novine as T

ROOT = Path(__file__).resolve().parent
T.APP = ROOT / "kartice"
T.IZDANJE = (ROOT / "test_kartice.txt").read_text(encoding="utf-8")   # 10 kartica od 30.11.2026.
check, draw, tap = T.check, T.draw, T.tap


def screen_ok(g, what):
    check(not g.errors, f"{what} stane na ekran " + "; ".join(g.errors[:3]))
    check(len(g.cmds) < 200, f"{what}: {len(g.cmds)} naredbi crtanja")


def run_session(lua, answers):
    """Prođi sesiju: answers je niz True/False; vrati broj prikazanih kartica."""
    tap(lua, 240, 420 + 45)                     # Počni
    shown = 0
    for _ in range(100):
        g = draw(lua)
        if "Gotovo za danas!" in g.texts:
            screen_ok(g, "završni ekran")
            return shown, g
        check("Prikaži odgovor" in g.texts, f"kartica {shown + 1}: prvo bez odgovora")
        tap(lua, 240, 300)                      # dodir na karticu otkriva odgovor
        g = draw(lua)
        screen_ok(g, f"kartica {shown + 1} s odgovorom")
        known = answers[shown] if shown < len(answers) else True
        tap(lua, 360 if known else 120, 750)    # Znam / Ne znam
        shown += 1
    check(False, "sesija nije završila")


def main():
    # 1. prvi dan: preuzme kartice, 10 novih
    lua, live = T.make_lua("2026-11-30", {})
    lua.globals().on_load(lua.globals().ctx)
    check(len(live.reqs) == 1 and "kartice.txt" in live.reqs[0], "preuzima kartice.txt pri prvom otvaranju")
    g = draw(lua)
    screen_ok(g, "početni ekran")
    check("Počni (10)" in g.texts and "Novih kartica" in g.texts, "početni ekran: 10 novih kartica")

    # 2. sesija: 3 puta "Ne znam" -> te se kartice vrate na kraj reda
    shown, g = run_session(lua, [True, False, True, False, True, True, False, True, True, True])
    check(shown == 13, f"3 kartice koje nisi znao ponove se u istoj sesiji ({shown} prikaza)")
    check("Znao si: 10" in g.texts and "Za ponoviti: 3" in g.texts, "završni ekran broji odgovore")
    files = live.files
    st = [l.split("|") for l in files["stanje.txt"].strip().split("\n")]
    check(len(st) == 10 and all(b == "1" for _, b, _ in st), "sve kartice u kutiji 1")
    check(len({d for _, _, d in st}) == 1, "sve kartice dospijevaju sutra")
    check(files["niz.txt"].endswith("|1"), "niz: 1 dan")

    # 3. sutra: 10 za ponavljanje, sve "Znam" -> kutija 2 (za 3 dana), niz 2
    lua, live = T.make_lua("2026-12-01", files)
    lua.globals().on_load(lua.globals().ctx)
    g = draw(lua)
    check("Počni (10)" in g.texts and "Za ponavljanje" in g.texts, "drugi dan: 10 za ponavljanje")
    shown, g = run_session(lua, [True] * 10)
    check(shown == 10, "drugi dan: 10 kartica")
    files = live.files
    check(all(l.split("|")[1] == "2" for l in files["stanje.txt"].strip().split("\n")), "znane kartice idu u kutiju 2")
    check(files["niz.txt"].endswith("|2"), "niz: 2 dana")

    # 4. treći dan: ništa ne dospijeva (kutija 2 = za 3 dana)
    lua, live = T.make_lua("2026-12-02", files)
    lua.globals().on_load(lua.globals().ctx)
    g = draw(lua)
    check("Sve je ponovljeno" in g.texts, "treći dan: nema ničega za ponavljanje")

    # 5. zaključani ekran
    lua, live = T.make_lua("2026-12-04", files, lock=True)
    lua.globals().on_load(lua.globals().ctx)
    g = draw(lua)
    screen_ok(g, "zaključani ekran")
    check("KARTICA DANA" in g.texts and "Odgovor:" in g.texts, "zaključani ekran prikazuje karticu dana s odgovorom")
    check(any("Danas za ponavljanje: 10" in t for t in g.texts), "zaključani ekran broji dospjele kartice")

    # 6. španjolski znakovi stižu do ekrana
    lua, live = T.make_lua("2026-11-30", {})
    lua.globals().on_load(lua.globals().ctx)
    tap(lua, 240, 465)
    g = draw(lua)
    check(any("¡Hola!" in t for t in g.texts) and "Španjolski" in g.texts, "prva kartica: ¡Hola! (Španjolski)")

    print("\nSve prošlo.")


if __name__ == "__main__":
    main()
