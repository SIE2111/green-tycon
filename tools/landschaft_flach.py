"""Schneidet die braune Erdkante unten von Gebaeude- und Landschaftsbildern ab, damit die Platte
ebenerdig im Boden liegt. Misst die Dicke selbst (Bildrand ganz links). Bilder ohne Kante bleiben unveraendert.
Aufruf: python tools/landschaft_flach.py            (alle Bilder in assets/gebaeude und assets/landschaft)
        python tools/landschaft_flach.py see        (nur assets/landschaft/see.png)
Nach gebaeude_freistellen.py oder dreierbild_teilen.py nochmal ausfuehren."""
import glob
import sys
import numpy as np
from PIL import Image


def flach(pfad):
    a = np.array(Image.open(pfad).convert("RGBA"))
    h, w = a.shape[:2]
    al = a[:, :, 3] > 10
    ys = np.nonzero(al[:, 3])[0]
    if len(ys) == 0:
        return False
    dicke = int(ys.max() - ys.min())
    if dicke <= 12:
        return False
    yl = int(ys.min())
    unten = h - 1 - dicke
    xs = np.arange(w)
    grenze = yl + (unten - yl) * (1 - np.abs(xs - (w - 1) / 2) / (w / 2)) + 3
    yy = np.arange(h)[:, None]
    a[yy > grenze[None, :], 3] = 0
    rest = np.nonzero((a[:, :, 3] > 10).any(axis=1))[0]
    Image.fromarray(a).crop((0, 0, w, int(rest.max()) + 1)).save(pfad)
    return True


if len(sys.argv) > 1:
    pfade = [f"assets/landschaft/{n}.png" for n in sys.argv[1:]]
else:
    pfade = sorted(glob.glob("assets/gebaeude/*.png") + glob.glob("assets/landschaft/*.png"))
for p in pfade:
    if flach(p):
        print("flach:", p)
