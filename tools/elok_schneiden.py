"""E-Lok der Gueterzuege: assets/bogen_roh/bogen_V20.* -> assets/verkehr/zug_elok_v.png (links) und _h.png (rechts)

Aufruf (im Projektordner):  python tools/elok_schneiden.py
"""
import sys
import tempfile
from pathlib import Path

import numpy as np
from PIL import Image

import gebaeude_freistellen as frei

ROOT = Path(__file__).resolve().parent.parent
BREITE = 224

if __name__ == "__main__":
    quelle = next(p for p in (ROOT / "assets/bogen_roh").glob("bogen_V20.*") if p.suffix != ".import")
    bogen = Image.open(quelle).convert("RGB")
    b, h = bogen.size
    for art, x in (("v", 0), ("h", b // 2)):
        with tempfile.TemporaryDirectory() as t:
            teil = Path(t) / f"zug_elok_{art}_1.png"
            bogen.crop((x, 0, x + b // 2, h)).save(teil)
            frei.MIN_LOCH_JE_BILD[f"zug_elok_{art}_1"] = 60   # im Stromabnehmer sieht man durch, sonst ist nichts weiss
            bild = frei.freistellen(teil)
        a = np.asarray(bild)[..., 3] > 40
        sp, ze = np.where(a.sum(0) > 2)[0], np.where(a.sum(1) > 2)[0]
        bild = bild.crop((sp[0], ze[0], sp[-1] + 1, ze[-1] + 1))
        bild = bild.resize((BREITE, round(bild.height * BREITE / bild.width)), Image.LANCZOS)
        bild.save(ROOT / f"assets/verkehr/zug_elok_{art}.png")
        print(art, bild.size)
