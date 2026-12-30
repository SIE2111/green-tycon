"""Ladepark: macht aus fuenf der sechs gemalten Behindertenplaetze normale Ladeplaetze (einer bleibt und wird freigehalten)
und legt alles, was vor den Autos steht (Saeulen, Insel, Baum, Zaun), als eigenes Bild daneben (Ladepark.gd, TileWorld).

  assets/gebaeude/ladepark_1.png  ->  assets/ladepark/leer.png und vorn.png

Die Punkte sind im Bild abgelesen: bei einem neuen Bild neu ablesen, auch die in scripts/Ladepark.gd. Braucht opencv-python.
"""
from pathlib import Path

import cv2
import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
SYMBOLE = [(200, 295), (246, 270), (292, 245), (340, 219), (385, 194)]
VORN = [
    [(322, 379), (345, 367), (395, 342), (455, 312), (497, 290), (490, 276), (447, 251), (447, 246), (452, 240), (485, 221), (505, 219), (560, 200), (767, 120),
     (767, 489), (150, 489), (244, 400), (261, 388), (261, 372), (270, 372), (270, 379), (285, 372), (300, 373)],
    [(327, 325), (340, 319), (347.5, 324), (347.5, 361), (337, 368), (330, 366), (322, 368), (315, 367), (318, 360), (327, 338)],
    [(389.5, 293), (401, 286), (409, 291), (409, 329), (398, 335.5), (385, 332), (379.5, 331), (389, 308)],
    [(457, 255), (469, 248), (478, 254), (478, 291), (466, 298.5), (458, 294), (448.5, 296), (449, 289), (457, 266)],
    [(359, 340), (372, 333.5), (379, 339), (379, 376), (360, 380)],
    [(411, 312), (421, 306.5), (429, 311), (429, 352), (411, 352)],
    [(491, 268), (501, 262), (509.5, 267), (509.5, 306), (491, 306)],
    [(497, 240), (503, 216), (520, 201), (537, 216), (545, 240), (538, 260), (500, 260)],
]
a = np.array(Image.open(ROOT / "assets/gebaeude/ladepark_1.png").convert("RGBA"))
h, w = a.shape[:2]


def flaeche(form, f=4):
    m = Image.new("L", (w * f, h * f), 0)
    ImageDraw.Draw(m).polygon([(x * f, y * f) for x, y in form], fill=255)
    return np.array(m.resize((w, h), Image.LANCZOS))


weg = np.zeros((h, w), np.uint8)
for x, y in SYMBOLE:
    feld = flaeche([(x - 21, y - 9), (x - 6, y - 14), (x + 21, y - 5), (x + 17, y + 8), (x - 6, y + 14), (x - 20, y + 5)]) > 128
    hell = a[..., :3].astype(int).mean(axis=2)
    weg[feld & (hell > np.median(hell[feld]) + 9)] = 255
weg = cv2.dilate(weg, np.ones((3, 3), np.uint8))
a[..., :3] = cv2.inpaint(a[..., :3].copy(), weg, 3, cv2.INPAINT_TELEA)
ziel = ROOT / "assets/ladepark"
ziel.mkdir(exist_ok=True)
Image.fromarray(a).save(ziel / "leer.png")
m = np.max([flaeche(f) for f in VORN], axis=0).astype(int)
v = a.copy()
v[..., 3] = (a[..., 3].astype(int) * m // 255).astype(np.uint8)
Image.fromarray(v).save(ziel / "vorn.png")
