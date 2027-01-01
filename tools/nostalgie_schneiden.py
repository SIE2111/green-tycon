"""Nostalgiezug: assets/bogen_roh/bogen_V21.* (3 x 2) -> assets/verkehr/<id>_v.png (oben) und _h.png (unten)

Aufruf (im Projektordner):  python tools/nostalgie_schneiden.py
"""
import tempfile
from pathlib import Path

import numpy as np
from PIL import Image

import gebaeude_freistellen as frei

ROOT = Path(__file__).resolve().parent.parent
BREITE = 224
BREITE_GERADE = 112
NAMEN = ["zug_dampflok", "zug_nostalgie_gruen", "zug_nostalgie_rot"]

# Dampflok genau von vorne und hinten (Bogen V22, 2 x 1): so schmal, dass sie zum schraegen Bild passt
def gerade():
    quelle = next((p for p in (ROOT / "assets/bogen_roh").glob("bogen_V22.*") if p.suffix != ".import"), None)
    if quelle is None:
        return
    bogen = Image.open(quelle).convert("RGB")
    b, h = bogen.size
    for i, art in enumerate(["vorn", "hinten"]):
        with tempfile.TemporaryDirectory() as t:
            teil = Path(t) / f"zug_dampflok_{art}_1.png"
            bogen.crop((i * b // 2, 0, (i + 1) * b // 2, h)).save(teil)
            bild = frei.freistellen(teil)
        a = np.asarray(bild)[..., 3] > 40
        sp, ze = np.where(a.sum(0) > 2)[0], np.where(a.sum(1) > 2)[0]
        bild = bild.crop((sp[0], ze[0], sp[-1] + 1, ze[-1] + 1))
        bild = bild.resize((BREITE_GERADE, round(bild.height * BREITE_GERADE / bild.width)), Image.LANCZOS)
        bild.save(ROOT / f"assets/verkehr/zug_dampflok_{art}.png")
        print("zug_dampflok", art, bild.size)

if __name__ == "__main__":
    gerade()
    quelle = next(p for p in (ROOT / "assets/bogen_roh").glob("bogen_V21.*") if p.suffix != ".import")
    bogen = Image.open(quelle).convert("RGB")
    b, h = bogen.size
    for i, name in enumerate(NAMEN):
        for zeile, art in enumerate("vh"):
            with tempfile.TemporaryDirectory() as t:
                teil = Path(t) / f"{name}_{art}_1.png"
                bogen.crop((i * b // 3, zeile * h // 2, (i + 1) * b // 3, (zeile + 1) * h // 2)).save(teil)
                frei.MIN_LOCH_JE_BILD[f"{name}_{art}_1"] = 12   # durch die Gelaender sieht man durch
                bild = frei.freistellen(teil)
            a = np.asarray(bild)[..., 3] > 40
            sp, ze = np.where(a.sum(0) > 2)[0], np.where(a.sum(1) > 2)[0]
            bild = bild.crop((sp[0], ze[0], sp[-1] + 1, ze[-1] + 1))
            bild = bild.resize((BREITE, round(bild.height * BREITE / bild.width)), Image.LANCZOS)
            bild.save(ROOT / f"assets/verkehr/{name}_{art}.png")
            print(name, art, bild.size)
