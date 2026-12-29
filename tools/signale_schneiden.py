"""Schneidet Bogen S8 (docs/signale_bogen.md): vier Bahnsignale nebeneinander auf Magenta.

    python tools/signale_schneiden.py

Alle vier bekommen dieselbe Leinwand, der Fuss steht immer unten in der Mitte.
"""
import glob

import numpy as np
from PIL import Image

NAMEN = ["alt_halt", "alt_fahrt", "neu_halt", "neu_fahrt"]
# Im Bild abgelesen, Anteile von Breite und Hoehe: Mitte des Sockels, Oberkante, Unterkante, halbe Breite
FUSS = [213 / 1400, 536 / 1400, 866 / 1400, 1186 / 1400]
OBEN, UNTEN, HALB = 84 / 788, 700 / 788, 160 / 1400
HOCH = 440

bild = np.asarray(Image.open(glob.glob("assets/bogen_roh/bogen_S8.*")[0]).convert("RGB")).astype(float)
h, b = bild.shape[:2]
magenta = np.minimum(bild[..., 0], bild[..., 2]) - bild[..., 1]
deckung = 1.0 - np.clip((magenta - 30.0) / 170.0, 0.0, 1.0)
rein = np.array([255.0, 0.0, 255.0])
farbe = (bild - rein * (1.0 - deckung[..., None])) / np.maximum(deckung[..., None], 0.05)
farbe = np.clip(farbe, 0, 255)
rest = np.clip(np.minimum(farbe[..., 0], farbe[..., 2]) - farbe[..., 1], 0, None)   # letzter rosa Schimmer
farbe[..., 0] -= rest
farbe[..., 2] -= rest
deckung = np.where(deckung < 0.25, 0.0, deckung)
ganz = Image.fromarray(np.dstack([farbe, deckung * 255]).astype("uint8"), "RGBA")
for name, x in zip(NAMEN, FUSS):
    aus = ganz.crop((round((x - HALB) * b), round(OBEN * h), round((x + HALB) * b), round(UNTEN * h)))
    aus = aus.resize((round(HOCH * aus.width / aus.height), HOCH), Image.LANCZOS)
    aus.save("assets/verkehr/signal_%s.png" % name)
    print(name, aus.size)
