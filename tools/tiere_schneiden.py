"""Tiere zuschneiden: assets/bogen_roh/bogen_T1.* und bogen_T2.* -> assets/tiere/<id>_1.png und _2.png
Prompts und Reihenfolge: docs/tiere_bogen.md.  Aufruf (im Projektordner):  python tools/tiere_schneiden.py
"""
import tempfile
from pathlib import Path

import gebaeude_freistellen as frei
from artikel_schneiden import schneide_raster

ROOT = Path(__file__).resolve().parent.parent
BOGEN = {"T1": ["hase", "eichhoernchen", "igel", "reh", "fuchs"], "T2": ["spatz", "schwalbe", "bussard", "storch"]}

if __name__ == "__main__":
    ziel = ROOT / "assets/tiere"
    ziel.mkdir(exist_ok=True)
    for nr, tiere in BOGEN.items():
        quelle = [p for p in (ROOT / "assets/bogen_roh").glob(f"bogen_{nr}.*") if p.suffix != ".import"]
        if not quelle:
            print(f"bogen_{nr} fehlt noch")
            continue
        ids = [f"{t}_{n}" for n in (1, 2) for t in tiere]
        for i in ids:
            frei.MIN_LOCH_JE_BILD[i + "_1"] = 150 if nr == "T1" else frei.NIE   # Voegel haben keine Loecher
        with tempfile.TemporaryDirectory() as t:
            schneide_raster(quelle[0], len(tiere), 2, ids, Path(t))
            for i in ids:
                bild = frei.freistellen(Path(t) / f"{i}_1.jpg")
                bild = bild.crop(bild.getbbox())
                bild.thumbnail((192, 192))
                bild.save(ziel / f"{i}.png")
                print(i, bild.size)
