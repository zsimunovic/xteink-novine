#!/usr/bin/env python3
"""Složi najnovije.txt (za InkApp "Novine") iz najnovijeg izdanja u mapi izdanja/.

Upotreba:  python3 napravi_katalog.py
"""
from datetime import datetime, timezone
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent


def main():
    izdanja = sorted((ROOT / "izdanja").glob("*.json"))
    if not izdanja:
        raise SystemExit("Nema izdanja u mapi izdanja/.")
    izd = json.loads(izdanja[-1].read_text(encoding="utf-8"))
    izd["generirano"] = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    (ROOT / "najnovije.txt").write_text(tekst_za_inkapp(izd), encoding="utf-8")
    print(f"najnovije.txt: izdanje {izd['datum']}")


def tekst_za_inkapp(izd):
    """Jednostavan redak-po-redak format koji Lua aplikacija čita bez JSON-a.

    Svaki redak je OZNAKA|vrijednost:  D datum, N naslov, R razdoblje, V vrijeme,
    U ukratko (više), S rubrika, T naslov članka, X tekst, Z zašto je važno,
    I izvor, K zanimljivost, A autor zanimljivosti, G generirano.
    """
    def red(oznaka, v):
        v = " ".join(str(v or "").split())  # bez novih redova
        return f"{oznaka}|{v}" if v else None

    out = [red("D", izd["datum"]), red("N", izd.get("naslov")), red("R", izd.get("razdoblje")),
           red("V", izd.get("vrijeme")), red("G", izd.get("generirano"))]
    out += [red("U", u) for u in izd.get("ukratko", [])]
    for r in izd.get("rubrike", []):
        out.append(red("S", r["naziv"]))
        for c in r.get("clanci", []):
            out += [red("T", c.get("naslov")), red("X", c.get("tekst")),
                    red("Z", c.get("zasto")), red("I", c.get("izvor"))]
    zan = izd.get("zanimljivost") or {}
    out += [red("K", zan.get("tekst")), red("A", zan.get("autor"))]
    return "\n".join(x for x in out if x) + "\n"


if __name__ == "__main__":
    main()
