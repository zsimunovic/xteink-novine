#!/usr/bin/env python3
"""Složi index.html i najnovije.txt/json (za InkApp) iz izdanja u mapi izdanja/.

Upotreba:  python3 napravi_katalog.py
Adresa stranice čita se iz config.json ("base_url").
"""
import json
from datetime import date, datetime, timezone
from html import escape
from pathlib import Path

ROOT = Path(__file__).resolve().parent
CFG = json.loads((ROOT / "config.json").read_text(encoding="utf-8"))
BASE = CFG["base_url"].rstrip("/") + "/"
MAX_IZDANJA = CFG.get("max_izdanja", 14)
MJESECI = ["siječnja", "veljače", "ožujka", "travnja", "svibnja", "lipnja", "srpnja",
           "kolovoza", "rujna", "listopada", "studenoga", "prosinca"]


def izdanja():
    out = []
    for p in sorted((ROOT / "izdanja").glob("*.json"), reverse=True):
        izd = json.loads(p.read_text(encoding="utf-8"))
        if (ROOT / "epub" / f"Novine-{izd['datum']}.epub").exists():
            out.append(izd)
    return out[:MAX_IZDANJA]


def naslov(izd):
    d = date.fromisoformat(izd["datum"])
    return f"Novine – {d.day}. {MJESECI[d.month - 1]} {d.year}."


def main():
    now = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    lista = izdanja()
    li = "\n".join(
        f'<li><a href="epub/Novine-{i["datum"]}.epub">{escape(naslov(i))}</a></li>' for i in lista
    )
    html = f"""<!doctype html>
<html lang="hr"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Novine</title>
<style>body{{font-family:Georgia,serif;max-width:36rem;margin:2rem auto;padding:0 1rem;line-height:1.5}}code{{background:#eee;padding:.1em .3em}}</style>
</head><body>
<h1>Novine</h1>
<p>Dnevni pregled vijesti za e-čitač.</p>
<ul>
{li}
</ul>
</body></html>
"""
    (ROOT / "index.html").write_text(html, encoding="utf-8")

    # Stalna adresa za InkApp "Novine": zadnje izdanje u JSON-u.
    if lista:
        najnovije = dict(lista[0])
        najnovije["format"] = 1
        najnovije["generirano"] = now
        (ROOT / "najnovije.json").write_text(
            json.dumps(najnovije, ensure_ascii=False, separators=(",", ":")), encoding="utf-8"
        )
        (ROOT / "najnovije.txt").write_text(tekst_za_inkapp(najnovije), encoding="utf-8")
    print(f"index.html: {len(lista)} izdanja")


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
