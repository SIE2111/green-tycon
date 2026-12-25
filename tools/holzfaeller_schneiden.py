"""Holzfaeller zuschneiden: assets/bogen_roh/bogen_H1.* -> assets/verkehr/holz_<pose>.png

Prompt und Reihenfolge: docs/holzfaeller_bogen.md. Alle Posen behalten denselben Massstab (der stehende Mann
ist 200 Punkte hoch), die Fuesse stehen unten in der Mitte. Der zweite Mann (holz_f1_...) bekommt ein blaues Hemd.

Aufruf (im Projektordner):  python tools/holzfaeller_schneiden.py
"""
import sys
import tempfile
from pathlib import Path

import numpy as np
from PIL import Image

import gebaeude_freistellen as frei
from artikel_schneiden import schneide_raster

ROOT = Path(__file__).resolve().parent.parent
ZIEL = ROOT / "assets" / "verkehr"
POSEN = ["geh1_v", "geh2_v", "trag1_v", "trag2_v", "geh_h", "trag_h", "axt1", "axt2"]   # wie im Bogen, Zeile fuer Zeile
HOCH = 200


def fuesse_mitte(bild):
    """Links und rechts leer auffuellen, bis die Fuesse (unterste 6 %) in der Mitte stehen."""
    a = np.asarray(bild)[..., 3] > 128
    xs = np.nonzero(a[int(a.shape[0] * 0.94):].any(axis=0))[0]
    m = (xs.min() + xs.max()) / 2
    halb = int(np.ceil(max(m, bild.width - m)))
    neu = Image.new("RGBA", (halb * 2, bild.height), (0, 0, 0, 0))
    neu.paste(bild, (round(halb - m), 0))
    return neu


def schritt2(bild):
    """In den Boegen ist Schritt 2 meist gleich Schritt 1: hier stehen die Beine enger, dann sieht man ihn gehen."""
    a = np.array(bild)
    neu = a.copy()
    huefte = int(a.shape[0] * 0.62)
    xs = np.arange(a.shape[1])
    m = a.shape[1] / 2
    for y in range(huefte, a.shape[0]):
        s = 1.0 - 0.45 * (y - huefte) / (a.shape[0] - huefte)
        q = np.round(m + (xs - m) / s).astype(int)
        gut = (q >= 0) & (q < a.shape[1])
        neu[y] = 0
        neu[y, gut] = a[y, q[gut]]
    return Image.fromarray(neu)


def blaues_hemd(bild):
    a = np.asarray(bild)
    hsv = np.asarray(bild.convert("RGB").convert("HSV")).astype(int)
    rot = (np.abs((hsv[..., 0] + 128) % 256 - 128) < 9) & (hsv[..., 1] > 135)   # nur kraeftiges Rot, nicht Haut und Holz
    hsv[..., 0] = np.where(rot, 150, hsv[..., 0])
    rgb = np.asarray(Image.fromarray(hsv.astype(np.uint8), "HSV").convert("RGB"))
    return Image.fromarray(np.dstack([rgb, a[..., 3]]), "RGBA")


def schneiden(quelle, ziel):
    frei.MAX_BREITE = 10 ** 6   # erst hier verkleinern, sonst hat jede Pose einen anderen Massstab
    for i in POSEN:
        frei.MIN_LOCH_JE_BILD[i + "_1"] = 150
    with tempfile.TemporaryDirectory() as t:
        schneide_raster(quelle, 4, 2, POSEN, Path(t))
        bilder = {}
        for i in POSEN:
            b = frei.freistellen(Path(t) / f"{i}_1.jpg")
            bilder[i] = b.crop(b.getbbox())
    mass = HOCH / bilder["geh1_v"].height
    bilder["geh2_v"], bilder["trag2_v"] = bilder["geh1_v"], bilder["trag1_v"]
    for i, b in bilder.items():
        b = fuesse_mitte(b.resize((max(1, round(b.width * mass)), max(1, round(b.height * mass))), Image.Resampling.LANCZOS))
        if "2_v" in i:
            b = schritt2(b)
        b.save(ziel / f"holz_{i}.png")
        blaues_hemd(b).save(ziel / f"holz_f1_{i}.png")
        print(i, b.size)


if __name__ == "__main__":
    q = [p for p in (ROOT / "assets/bogen_roh").glob("bogen_H1.*") if p.suffix != ".import"]
    if not q:
        sys.exit("assets/bogen_roh/bogen_H1.* fehlt noch (Prompt: docs/holzfaeller_bogen.md)")
    schneiden(q[0], ZIEL)
