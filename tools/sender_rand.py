"""Sender am Berg: die flache Bodenplatte (braune Seiten, Zaun) laeuft weich aus, damit er im Fels steht.
Aufruf (im Projektordner):  python tools/sender_rand.py   (je Bild nur einmal, Merker im PNG)"""
import numpy as np
from PIL import Image, PngImagePlugin

PFAD = "assets/gebaeude/sender_1.png"
im = Image.open(PFAD)
if "sender_rand" in im.info:
    raise SystemExit("schon erledigt")
a = np.array(im.convert("RGBA")).astype(float)
h, w = a.shape[:2]
yy, xx = np.mgrid[0:h, 0:w].astype(float)
winkel = np.arctan2(yy - 470, xx - 384)
r = np.hypot((xx - 384) / 370.0, (yy - 470) / 200.0)
r += 0.06 * np.sin(5 * winkel + 1) + 0.04 * np.sin(11 * winkel) + 0.025 * np.sin(23 * winkel + 2)   # unregelmaessig wie Fels
m = np.clip((0.98 - r) / 0.3, 0, 1)
m = m * m * (3 - 2 * m)
oben = np.clip((yy - 400) / 60.0, 0, 1)   # Mast, Tannen und Dach oben bleiben ganz
a[..., 3] *= 1 - oben * (1 - m)
info = PngImagePlugin.PngInfo()
for k, v in im.info.items():
    if isinstance(v, str):
        info.add_text(k, v)
info.add_text("sender_rand", "1")
Image.fromarray(a.round().astype(np.uint8), "RGBA").save(PFAD, pnginfo=info)
print("fertig")
