"""Weicht die Wasser-Raute am Rand von assets/landschaft/bruecke.png auf,
damit sie ohne harte Kante in den Fluss uebergeht. Nach gebaeude_freistellen.py ausfuehren."""
from PIL import Image
import numpy as np
P = "assets/landschaft/bruecke.png"
im = np.array(Image.open(P).convert("RGBA")).astype(float)
h, w = im.shape[:2]
ys, xs = np.mgrid[0:h, 0:w]
# Raute: Mitte (w/2, h/2), Halbbreite w/2, Halbhoehe h/2
d = 1.0 - (np.abs(xs - w / 2) / (w / 2) + np.abs(ys - h / 2) / (h / 2))   # 0 am Rand, 1 in der Mitte
wasser = im[..., 2] > im[..., 0] + 20
fade = np.clip(d / 0.14, 0, 1)
a = im[..., 3]
im[..., 3] = np.where(wasser, a * fade, a)
Image.fromarray(im.astype("uint8"), "RGBA").save(P)
print("Kanten weich")
