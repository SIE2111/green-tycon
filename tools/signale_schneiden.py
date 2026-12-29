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

# Rueckseite des Lichtsignals (Wunsch des Nutzers 29.12.2026: Signale schauen zum Zug): dieselbe Tafel ohne Lampen
from PIL import ImageDraw   # noqa: E402
hinten = Image.open("assets/verkehr/signal_neu_halt.png").convert("RGBA")
a = np.asarray(hinten).copy()
a[50:180, 149:] = 0   # die Blenden der Lampen stehen seitlich heraus
hinten = Image.fromarray(a, "RGBA")
gross = hinten.resize((hinten.width * 4, hinten.height * 4), Image.LANCZOS)
z = ImageDraw.Draw(gross)
tafel = [(88, 68), (95, 61), (140, 51), (148, 57), (148, 171), (141, 179), (96, 187), (88, 178)]
z.polygon([(x * 4, y * 4) for x, y in tafel], fill=(66, 69, 74, 255), outline=(22, 22, 24, 255), width=7)
z.line([(x * 4, y * 4) for x, y in [(94, 74), (142, 63)]], fill=(98, 102, 108, 255), width=6)
z.polygon([(x * 4, y * 4) for x, y in [(104, 92), (132, 86), (132, 146), (104, 152)]], fill=(84, 88, 93, 255), outline=(22, 22, 24, 255), width=6)
z.polygon([(x * 4, y * 4) for x, y in [(114, 150), (124, 148), (124, 186), (114, 188)]], fill=(104, 108, 114, 255), outline=(22, 22, 24, 255), width=5)
gross.resize(hinten.size, Image.LANCZOS).save("assets/verkehr/signal_neu_hinten.png")
