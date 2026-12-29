"""Schneidet Bogen S9 (docs/ampel_bogen.md): Autoampeln, Ampeln fuer Fussgaenger und Raeder, Strassenlampe.

    python tools/ampel_schneiden.py

Gemini hat die Autoampel nur mit zwei Lichtern gemalt. Das dritte wird hier eingesetzt (Rot, Orange, Gruen untereinander),
dazu entstehen die Zustaende "Rot und Orange" und "aus" (Gruen blinkt). Alle Punkte sind im Bild abgelesen.
"""
import glob

import numpy as np
from PIL import Image

bild = np.asarray(Image.open(glob.glob("assets/bogen_roh/bogen_S9.*")[0]).convert("RGB")).astype(float)


def frei(teil):
    """Magenta weg, wie in signale_schneiden.py"""
    magenta = np.minimum(teil[..., 0], teil[..., 2]) - teil[..., 1]
    deckung = 1.0 - np.clip((magenta - 30.0) / 170.0, 0.0, 1.0)
    farbe = (teil - np.array([255.0, 0.0, 255.0]) * (1.0 - deckung[..., None])) / np.maximum(deckung[..., None], 0.05)
    farbe = np.clip(farbe, 0, 255)
    rest = np.clip(np.minimum(farbe[..., 0], farbe[..., 2]) - farbe[..., 1], 0, None)
    farbe[..., 0] -= rest
    farbe[..., 2] -= rest
    return np.dstack([farbe, np.where(deckung < 0.25, 0.0, deckung) * 255])


def speichern(teil, ziel, hoch):
    aus = Image.fromarray(frei(teil).astype("uint8"), "RGBA")
    aus.resize((round(hoch * aus.width / aus.height), hoch), Image.LANCZOS).save(ziel)
    print(ziel, aus.size)


# ---- Autoampel ----
OBEN, UNTEN, BREIT = 285, 1346, 236      # Ausschnitt; der Fuss steht in der Mitte
LINKS = [290, 599, 909]                  # linker Rand bei Rot, Orange, Gruen
SCHNITT, WEITE = 198, 133                # Zeile zwischen den beiden Lampen, Abstand der Lampen
rot, orange, gruen = [bild[OBEN:UNTEN, x:x + BREIT].copy() for x in LINKS]


def linse(b, kanal):   # wo leuchtet die untere Lampe?
    l = b[SCHNITT:SCHNITT + WEITE]
    return (l[..., kanal] > 120) & (l.max(axis=2) - l.min(axis=2) > 70) & (l.min(axis=2) < 150)


def zelle(b):
    """Die untere Lampe als Zwischenstueck; die schraege Ecke des Kastens wird durch den geraden Rand ersetzt"""
    z = b[SCHNITT:SCHNITT + WEITE].copy()
    x = 175
    z[104:, x:] = z[104 - (WEITE - 104):104, x:]
    return z


maske = np.zeros((WEITE, BREIT), bool)
yy, xx = np.mgrid[0:WEITE, 0:BREIT]
kreis = (xx - 140) ** 2 + (yy - 80) ** 2 < 46 ** 2
maske_o, maske_g = linse(orange, 0) & kreis, linse(gruen, 1) & kreis
aus = rot.copy()                         # beide Lampen dunkel: oben von Gruen, unten von Rot ohne roten Schein
aus[:SCHNITT] = gruen[:SCHNITT]
unten = aus[SCHNITT:SCHNITT + 150]
sichtbar = (np.minimum(unten[..., 0], unten[..., 2]) - unten[..., 1]) < 30
grau = unten.mean(axis=2, keepdims=True) * np.array([0.98, 1.0, 1.0])
aus[SCHNITT:SCHNITT + 150] = np.where(sichtbar[..., None], grau, unten)
dunkel_o, dunkel_g = zelle(aus), aus[SCHNITT:].copy()
dunkel_o[maske_o] *= np.array([1.15, 0.8, 0.45])
dunkel_g[:WEITE][maske_g] *= np.array([0.6, 1.05, 0.65])
hell_o = zelle(orange)
warm = (hell_o[..., 0] > 110) & (hell_o[..., 0] - hell_o[..., 2] > 40)
hell_o[..., 1] = np.where(warm, hell_o[..., 1] * 0.74, hell_o[..., 1])   # Gelb wird Orange
hell_g = gruen[SCHNITT:]

for name, o, m, u in [("ampel_rot", rot, dunkel_o, dunkel_g), ("ampel_orange", aus, hell_o, dunkel_g),
                      ("ampel_gruen", aus, dunkel_o, hell_g), ("ampel_rotorange", rot, hell_o, dunkel_g),
                      ("ampel_aus", aus, dunkel_o, dunkel_g)]:
    mast = 230                           # so weit unter dem Schnitt beginnt der glatte Mast; dort fehlt danach ein Stueck
    ganz = np.vstack([o[:SCHNITT], m, u[:mast], u[mast + WEITE:]])
    speichern(ganz, "assets/verkehr/%s.png" % name, 440)

# ---- Fussgaenger und Raeder ----
OBEN2, UNTEN2, BREIT2 = 490, 1346, 260
r, g = [bild[OBEN2:UNTEN2, x:x + BREIT2].copy() for x in (1527, 1839)]
speichern(r, "assets/verkehr/fussampel_rot.png", 340)
speichern(g, "assets/verkehr/fussampel_gruen.png", 340)
dunkel = g.copy()
dunkel[616 - OBEN2 + 55:800 - OBEN2] = r[616 - OBEN2 + 55:800 - OBEN2]
speichern(dunkel, "assets/verkehr/fussampel_aus.png", 340)

# ---- Strassenlampe: der Mast steht links, der Arm zeigt nach rechts ----
speichern(bild[275:1346, 2160:2545], "assets/landschaft/strassenlampe.png", 440)
