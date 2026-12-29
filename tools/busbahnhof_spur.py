"""Busbahnhof: nimmt den vorderen gemalten Bus aus dem Bild (dort fahren echte Busse durch, Verkehr.gd) und legt alles,
was vor der Fahrspur steht (Baum, Schild), als eigenes Bild daneben, damit Busse dahinter vorbeifahren.

  assets/gebaeude/busbahnhof_1.png  ->  assets/busbahnhof/leer.png und vorn.png

Die Punkte sind im Bild abgelesen: bei einem neuen Bild neu ablesen. Aufruf: python tools/busbahnhof_spur.py
"""
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
BUS = [(136, 262), (143, 252), (163, 244), (186, 244), (250, 275), (316, 309), (322, 330), (330, 368), (306, 392), (262, 392), (136, 328)]
STRICHE = [153, 194, 235, 275]            # Anfang der Mittelstriche unter dem Bus
BORD = lambda x: 317 + (x - 145) * 0.572   # Bordstein vorn
VORN = {
    "krone": [(24, 160), (112, 160), (112, 250), (92, 266), (62, 266), (24, 262)],
    "stamm": [(65.5, 255), (74.5, 255), (74.5, 302), (65, 302)],
    "tafel": [(345.5, 376), (360, 370.5), (360, 389.5), (345.5, 396)],
    "plan": [(339.5, 399), (350, 399), (350, 408), (345, 412), (339.5, 408)],
    "stange": [(341.5, 375.5), (346, 375.5), (346, 456.5), (341.5, 456.5)],
}
STEIG = [(176, 241), (320, 319)]          # Unterkante vom Bordstein am Bussteig, vom Bus verdeckt

# Der zweite gemalte Bus unter dem Dach fuhr nie weg (Nutzer, 29.12.2026): Umriss links und rechts der Saeule
BUS2 = [[(342.5, 239), (375, 256.5), (377, 258.5), (390.5, 256), (394, 262), (395, 268), (395, 279.5), (378, 273), (362, 264.5), (341.5, 252)],
    [(412, 262), (414, 256), (418.5, 251), (437, 233), (456, 220.5), (470, 226), (500, 242), (504.5, 250), (504.5, 268), (508, 284), (508, 294), (467, 316), (461, 315.5), (440, 306), (411.5, 293)]]
BORD2 = lambda x: 272.5 + (x - 505) * 0.565   # Oberkante vom Bordstein hinten

def gross(form, groesse, f=4):
    m = Image.new("L", (groesse[0] * f, groesse[1] * f), 0)
    ImageDraw.Draw(m).polygon([(x * f, y * f) for x, y in form], fill=255)
    return m.resize(groesse, Image.LANCZOS)

voll = Image.open(ROOT / "assets/gebaeude/busbahnhof_1.png").convert("RGBA")
a = np.asarray(voll).astype(float)
h, w = a.shape[:2]
yy, xx = np.mgrid[0:h, 0:w]
m = np.asarray(gross(BUS, (w, h)).filter(ImageFilter.GaussianBlur(1.2))).astype(float) / 255
m *= np.clip(BORD(xx) + 1 - yy, 0, 1)
# Asphalt: Farbe von links nach rechts gemischt, Koernung vom freien Stueck rechts
links = np.median(a[262:280, 112:130, :3], axis=(0, 1))
rechts = np.median(a[385:405, 325:336, :3], axis=(0, 1))
t = np.clip((xx - 130) / 190, 0, 1)[..., None]
grund = links * (1 - t) + rechts * t
zufall = np.random.default_rng(3).normal(0, 1, (h, w)) * 255
korn = np.asarray(Image.fromarray((128 + zufall / 6).clip(0, 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(1.6))).astype(float) - 128
grund = grund + (korn * 0.2)[..., None]
strich = np.zeros((h, w))
for x in STRICHE:
    y = 251 + (x - 112) * 0.549
    strich = np.maximum(strich, np.asarray(gross([(x, y), (x + 3, y - 1.6), (x + 27, y + 11.8), (x + 25, y + 14.2)], (w, h))).astype(float) / 255)
grund = grund * (1 - strich[..., None] * 0.85) + np.array([226, 222, 212]) * strich[..., None] * 0.85
(x0, y0), (x1, y1) = STEIG
stein = np.asarray(gross([(x0, y0), (x1, y1), (x1, y1 - 14), (x0, y0 - 14)], (w, h))).astype(float) / 255
grund = grund * (1 - stein[..., None]) + np.array([196, 189, 178]) * stein[..., None]
for (ax, ay), (bx, by) in [STEIG, ((139, BORD(139)), (264, BORD(264)))]:
    linie = np.asarray(gross([(ax, ay - 0.8), (bx, by - 0.8), (bx, by + 0.8), (ax, ay + 0.8)], (w, h))).astype(float) / 255
    grund = grund * (1 - linie[..., None]) + np.array([58, 53, 50]) * linie[..., None]
leer = a.copy()
leer[..., :3] = a[..., :3] * (1 - m[..., None]) + grund * m[..., None]
# Hinter dem zweiten Bus: Fahrbahn im Schatten vom Dach, Bordstein und Gehsteig vor dem Haus
m2 = np.maximum(*[np.asarray(gross(f, (w, h))).astype(float) / 255 for f in BUS2])
schatten = np.median(a[238:246, 322:334, :3], axis=(0, 1))
hell = np.median(a[318:330, 512:530, :3], axis=(0, 1))
platte = np.median(a[262:270, 512:530, :3], axis=(0, 1))
F = 4   # vierfach gerechnet, damit die schraegen Kanten glatt sind
gy, gx = (np.mgrid[0:h * F, 0:w * F] + 0.5) / F
unter = gy - BORD2(gx)
fein = np.where((unter > 17)[..., None], schatten, hell)
fein = np.where((unter < 9)[..., None], np.array([150, 144, 138]), fein)     # Bordstein, Seite im Schatten
fein = np.where((unter < 4)[..., None], np.array([205, 198, 186]), fein)
fein = np.where((unter < 0)[..., None], platte, fein)
fuge = (unter < -1) & ((np.abs(unter + 13) < 0.35) | (np.abs((gx * 0.565 + gy) % 26 - 13) < 0.35))
fein = np.where(fuge[..., None], np.array([150, 142, 132]), fein)            # Fugen der Platten
for y, dick, farbe in ((0, 0.75, (58, 53, 50)), (9, 0.75, (58, 53, 50)), (4, 0.4, (95, 88, 82))):
    fein = np.where((np.abs(unter - y) < dick)[..., None], np.array(farbe), fein)
grund = fein.reshape(h, F, w, F, 3).mean(axis=(1, 3)) + (korn * 0.2)[..., None]
leer[..., :3] = leer[..., :3] * (1 - m2[..., None]) + grund * m2[..., None]
Image.fromarray(leer.round().clip(0, 255).astype(np.uint8), "RGBA").save(ROOT / "assets/busbahnhof/leer.png")

# Von der Krone nur das Laub: die graue Strasse dahinter gehoert nicht dazu
bunt = (a[..., :3].max(2) - a[..., :3].min(2) > 34) | (a[..., :3].max(2) < 95)
bunt = np.asarray(Image.fromarray((bunt * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(3)).filter(ImageFilter.MinFilter(3))).astype(float) / 255
vorn = np.zeros((h, w))
for name, form in VORN.items():
    teil = np.asarray(gross(form, (w, h))).astype(float) / 255
    vorn = np.maximum(vorn, teil * bunt if name == "krone" else teil)
v = a.copy()
v[..., 3] *= vorn
Image.fromarray(v.round().astype(np.uint8), "RGBA").save(ROOT / "assets/busbahnhof/vorn.png")
