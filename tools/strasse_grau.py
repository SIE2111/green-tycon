# Eine Farbe fuer Strasse und Bruecke (Wunsch des Nutzers 1.1.2027): Der Asphalt bekommt das Grau der gemalten Bruecke,
# die roten Streifen auf den Bruecken werden grau. Nach einem neuen Asphalt- oder Brueckenbild noch einmal laufen lassen.
import os
import numpy as np
from PIL import Image

os.chdir(os.path.join(os.path.dirname(__file__), ".."))

def lies(p):
    return np.array(Image.open(p).convert("RGBA")).astype(float)

def fahrbahn(a):   # Median der grauen Fahrbahnpixel
    r, g, b, al = a[..., 0], a[..., 1], a[..., 2], a[..., 3]
    grau = (al > 250) & (abs(r - g) < 8) & (abs(b - g) < 12) & (g > 95) & (g < 165)
    return np.array([np.median(x[grau]) for x in (r, g, b)])

ziel = fahrbahn(lies("assets/landschaft/bruecke_stein.png"))
a = lies("assets/boden/asphalt.png")
mitte = a[..., :3].mean(axis=(0, 1))
a[..., :3] = np.clip(ziel + (a[..., :3] - mitte) * 0.8, 0, 255)   # Koernung bleibt
Image.fromarray(a.astype(np.uint8)).save("assets/boden/asphalt.png")

for p in ["assets/landschaft/bruecke_stein.png", "assets/landschaft/bruecke_1990.png", "assets/landschaft/ueberfuehrung.png"]:
    if not os.path.exists(p):
        continue
    a = lies(p)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    # rote Radstreifen: matt rot. Blumen sind viel kraeftiger und liegen neben Gruen.
    rot = (a[..., 3] > 0) & (r - g > 18) & (r - b > 12) & (abs(g - b) < 28) & (r > 105) & (r < 225) & (g > 70) & (g < 175) & (r - g < 85)
    hell = a[..., :3][rot].mean(axis=1)
    if rot.any():
        a[..., :3][rot] = np.clip(ziel + (hell - np.median(hell))[:, None] * 0.6, 0, 255)
    Image.fromarray(a.astype(np.uint8)).save(p)
    print(p, int(rot.sum()))
print("grau", ziel)
