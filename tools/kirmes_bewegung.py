# -*- coding: utf-8 -*-
# Vergnuegungspark in Bewegung (Bild aus Bogen K1, tools/kirmes_park.py): legt fest, wo die Gondeln haengen und wo
# der Zug faehrt (scripts/KirmesDaten.gd), schneidet Felge, Stuetzen und Nabe aus, die VOR den Gondeln liegen
# (assets/kirmes/<id>_vorn.png), und malt fuer Menues Gondeln und Zug ins Gebaeudebild. Kirmes.gd bewegt sie.
# Reihenfolge bei einem neuen Bild: kirmes_park.py, uebergaenge.py, Punkte unten neu ablesen, kirmes_bewegung.py, vorschau_bilder.py
import math

import cv2
import numpy as np
from PIL import Image
from PIL.PngImagePlugin import PngInfo

BILD = "vergnuegungspark"
GONDELN = 16
GONDEL_BREIT, WAGEN_BREIT, WAGEN_ABSTAND = 38, 25, 23   # wie in Kirmes.gd
# Haken zwischen den beiden Felgen, vordere Felge, vordere Stuetzen, Nabe
HAKEN = [(282, 15), (237, 37), (194, 79), (164, 129), (145, 186), (141, 245), (155, 297), (332, 20), (372, 41), (397, 81), (407, 134), (397, 185)]
FELGE = [(310, 15), (230, 45), (154, 200), (420, 160), (250, 355), (327, 327), (405, 62), (158, 245)]
STUETZEN = [((285, 208), (217, 415)), ((295, 210), (246, 420)), ((310, 207), (379, 338)), ((317, 205), (402, 347))]
NABE = (301, 191, 19)
# Schiene in Fahrtrichtung: grosser Berg, Tal, Kehre rechts, vorne unten zurueck, hinauf, Kehre links
SCHIENE = [(459, 185), (470, 152), (492, 133), (535, 124), (570, 126), (605, 141), (630, 167), (650, 202), (670, 242), (690, 277), (708, 307), (730, 329),
           (762, 341), (800, 343), (838, 348), (862, 366), (866, 385), (843, 407), (805, 421), (767, 422), (725, 407), (700, 385), (680, 355), (660, 325),
           (637, 292), (615, 273), (590, 265), (565, 271), (535, 273), (505, 262), (480, 242), (463, 215)]

mitte = Image.open("assets/kirmes/%s.png" % BILD).convert("RGBA")
a = np.array(mitte)
(cx, cy), (bw, bh), winkel = cv2.fitEllipse(np.array(HAKEN, np.float32))
felge = cv2.fitEllipse(np.array(FELGE, np.float32))
m = np.zeros(a.shape[:2], np.uint8)
cv2.ellipse(m, felge, 255, 9, cv2.LINE_AA)
for p, q in STUETZEN:
    cv2.line(m, p, q, 255, 10, cv2.LINE_AA)
cv2.circle(m, NABE[:2], NABE[2], 255, -1, cv2.LINE_AA)
v = a.copy()
v[..., 3] = (v[..., 3].astype(int) * m // 255).astype(np.uint8)
vorn = Image.fromarray(v)
vorn.save("assets/kirmes/%s_vorn.png" % BILD)

with open("scripts/KirmesDaten.gd", "w", encoding="utf-8", newline="\n") as f:
    f.write("# Erzeugt von tools/kirmes_bewegung.py, nicht von Hand aendern\n")
    f.write("const RAD := {\"%s\": [Vector2(%.1f, %.1f), Vector2(%.1f, %.1f), %.2f, %d]}\n" % (BILD, cx, cy, bw / 2, bh / 2, winkel, GONDELN))
    f.write("const BAHN := {\"%s\": [%s]}\n" % (BILD, ", ".join("Vector2(%d, %d)" % p for p in SCHIENE)))

# Standbild fuer Karten und Menues
lade = lambda n, b: (lambda i: i.resize((b, round(i.height * b / i.width)), Image.Resampling.LANCZOS))(Image.open("assets/kirmes/%s.png" % n).convert("RGBA"))
bild = mitte.copy()
w = math.radians(winkel)
for i in range(GONDELN):
    g = lade(["gondel_rot", "gondel_orange", "gondel_gelb"][i % 3], GONDEL_BREIT)
    t = math.tau * i / GONDELN
    x, y = bw / 2 * math.cos(t), bh / 2 * math.sin(t)
    ort = (round(cx + x * math.cos(w) - y * math.sin(w) - g.width / 2), round(cy + x * math.sin(w) + y * math.cos(w) - 3))
    lage = Image.new("RGBA", bild.size)
    lage.paste(g, ort)
    bild = Image.alpha_composite(bild, lage)
bild = Image.alpha_composite(bild, vorn)
for x, y, name, dreh in ((566, 125, "bahn_mitte", 3), (590, 133, "bahn_vorn", 28)):
    z = lade(name, WAGEN_BREIT)
    lage = Image.new("RGBA", bild.size)
    lage.paste(z, (x - z.width // 2, y - z.height + 2))
    bild = Image.alpha_composite(bild, lage.rotate(-dreh, Image.Resampling.BICUBIC, center=(x, y)))
info = PngInfo()
info.add_text("uebergang", "1")   # Rand ist schon weich
bild.save("assets/gebaeude/%s_1.png" % BILD, pnginfo=info)
print("fertig", cx, cy, bw, bh, winkel, "Felge", felge)
