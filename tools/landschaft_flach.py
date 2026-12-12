"""Schneidet die braune Erdkante unten von Landschafts-Platten ab, damit sie ebenerdig im Boden liegen.
Aufruf: python tools/landschaft_flach.py see huegel_wald bauernhof_felder   (nach gebaeude_freistellen.py)"""
import sys
import numpy as np
from PIL import Image

DICKE = {"see": 33, "huegel_wald": 38, "bauernhof_felder": 35}  # Dicke der Erdkante in Pixeln

for name in sys.argv[1:]:
    pfad = f"assets/landschaft/{name}.png"
    a = np.array(Image.open(pfad).convert("RGBA"))
    h, w = a.shape[:2]
    al = a[:, :, 3] > 10
    yl = int(np.nonzero(al[:, 2])[0].min())          # obere Ecke links = Mitte der Platte
    unten = h - 1 - DICKE.get(name, 35)              # untere Spitze der Oberflaeche
    xs = np.arange(w)
    grenze = yl + (unten - yl) * (1 - np.abs(xs - (w - 1) / 2) / (w / 2))
    yy = np.arange(h)[:, None]
    a[yy > grenze[None, :] + 1, 3] = 0
    ys = np.nonzero((a[:, :, 3] > 10).any(axis=1))[0]
    Image.fromarray(a).crop((0, 0, w, int(ys.max()) + 1)).save(pfad)
    print(name, "flach gemacht", w, int(ys.max()) + 1)
