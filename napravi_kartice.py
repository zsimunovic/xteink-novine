#!/usr/bin/env python3
"""Provjeri dnevne kartice (kartice/izvor/*.json) i složi kartice.txt za InkApp "Kartice".

Upotreba:  python3 napravi_kartice.py
kartice.txt sadrži kartice iz zadnjih DANA dana, u formatu redak-po-redak:
  D|datum zadnjih kartica
  C|id kartice (GGGG-MM-DD-NN)   K|kategorija   P|prednja   O|odgovor   E|primjer (neobavezno)
"""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent
IZVOR = ROOT / "kartice" / "izvor"
DANA = 30
KATEGORIJE = {"jezik", "ai", "znanje", "vijesti"}


def jedan_red(v):
    return " ".join(str(v or "").split()).replace("|", "/")


def ucitaj():
    sve, greske = [], []
    vidjeno = {}
    for p in sorted(IZVOR.glob("*.json")):
        d = json.loads(p.read_text(encoding="utf-8"))
        datum = d.get("datum") or p.stem
        if datum != p.stem:
            greske.append(f"{p.name}: datum {datum} ne odgovara imenu datoteke")
        for i, k in enumerate(d.get("kartice", []), 1):
            kid = f"{datum}-{i:02d}"
            if k.get("kat") not in KATEGORIJE:
                greske.append(f"{kid}: nepoznata kategorija {k.get('kat')!r}")
            if not k.get("prednja") or not k.get("odgovor"):
                greske.append(f"{kid}: nedostaje prednja ili odgovor")
            kljuc = jedan_red(k.get("prednja")).lower()
            if kljuc in vidjeno:
                greske.append(f"{kid}: ista prednja strana kao {vidjeno[kljuc]}")
            vidjeno[kljuc] = kid
            sve.append((datum, kid, k))
    return sve, greske


def main():
    sve, greske = ucitaj()
    if not sve:
        sys.exit("Nema kartica u kartice/izvor/.")
    datumi = sorted({d for d, _, _ in sve})
    zadnji = datumi[-DANA:]
    redovi = [f"D|{datumi[-1]}"]
    for datum, kid, k in sve:
        if datum not in zadnji:
            continue
        redovi += [f"C|{kid}", f"K|{k['kat']}", f"P|{jedan_red(k['prednja'])}", f"O|{jedan_red(k['odgovor'])}"]
        if k.get("primjer"):
            redovi.append(f"E|{jedan_red(k['primjer'])}")
    (ROOT / "kartice.txt").write_text("\n".join(redovi) + "\n", encoding="utf-8")
    n = sum(1 for d, _, _ in sve if d in zadnji)
    print(f"kartice.txt: {n} kartica iz {len(zadnji)} dana (zadnji {datumi[-1]})")
    for g in greske:
        print("UPOZORENJE:", g)


if __name__ == "__main__":
    main()
