"""Max' Transporter: assets/bogen_roh/bogen_V23.* (2 Spalten: Raeder, Autos; oben _v, unten _h) -> assets/verkehr/liefer_*.png

Aufruf (im Projektordner):  python tools/liefer_schneiden.py
"""
import tempfile
from pathlib import Path

import numpy as np
from PIL import Image

import gebaeude_freistellen as frei

ROOT = Path(__file__).resolve().parent.parent
BREITE = 248

if __name__ == "__main__":
    quelle = next(p for p in (ROOT / "assets/bogen_roh").glob("bogen_V23.*") if p.suffix != ".import")
    bogen = Image.open(quelle).convert("RGB")
    b, h = bogen.size
    for i, art in enumerate(("rad", "auto")):
        for j, seite in enumerate(("v", "h")):
            with tempfile.TemporaryDirectory() as t:
                name = f"liefer_{art}_{seite}"
                teil = Path(t) / f"{name}_1.png"
                bogen.crop((i * b // 2, j * h // 2, (i + 1) * b // 2, (j + 1) * h // 2)).save(teil)
                frei.MIN_LOCH_JE_BILD[f"{name}_1"] = 60   # zwischen Raedern und Rampen sieht man durch
                bild = frei.freistellen(teil)
            a = np.asarray(bild)[..., 3] > 40
            sp, ze = np.where(a.sum(0) > 2)[0], np.where(a.sum(1) > 2)[0]
            bild = bild.crop((sp[0], ze[0], sp[-1] + 1, ze[-1] + 1))
            bild = bild.resize((BREITE, round(bild.height * BREITE / bild.width)), Image.LANCZOS)
            bild.save(ROOT / f"assets/verkehr/{name}.png")
            print(name, bild.size)
