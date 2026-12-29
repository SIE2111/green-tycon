# Runde Tuerknoepfe ueber den Haeusern als ein Bild (assets/items/_tuerknopf.png): Spalten normal, darueber, gedrueckt,
# Zeilen rot, gruen, grau. Ein gemeinsames Bild, damit alle Knoepfe auf einmal gezeichnet werden.
import os
from PIL import Image, ImageDraw

os.chdir(os.path.join(os.path.dirname(__file__), '..'))
FARBEN = [[(0.78, 0.16, 0.12), (0.92, 0.28, 0.2), (0.58, 0.1, 0.08)],
          [(0.2, 0.55, 0.28), (0.3, 0.72, 0.38), (0.14, 0.4, 0.2)],
          [(0.42, 0.44, 0.46), (0.55, 0.57, 0.6), (0.3, 0.31, 0.33)]]
F = 34      # Groesse im Spiel
G = 128     # Feld im Bild, der Knopf ist 102 gross und sitzt links oben mit 13 Rand
UE = 4
k = 3 * UE
bild = Image.new('RGBA', (3 * G, 3 * G), (0, 0, 0, 0))
for z in range(3):
    for s in range(3):
        n = Image.new('RGBA', (F * k, F * k), (255, 202, 59, 0))
        d = ImageDraw.Draw(n)
        d.ellipse((0, 0, F * k - 1, F * k - 1), fill=(255, 201, 59, 255))
        d.ellipse((2 * k, 2 * k, (F - 2) * k - 1, (F - 2) * k - 1), fill=tuple(round(c * 255) for c in FARBEN[z][s]) + (255,))
        w = (255, 250, 230, 255)
        p = lambda x, y: ((17 + x) * k, (17 + y) * k)
        d.line([p(0, -9), p(8, -9), p(8, 9), p(0, 9)], fill=w, width=round(2.5 * k), joint='curve')
        d.line([p(-10, 0), p(1, 0)], fill=w, width=3 * k)
        d.polygon([p(5, 0), p(-2, -6), p(-2, 6)], fill=w)
        bild.paste(n.resize((F * 3, F * 3), Image.LANCZOS), (s * G + 13, z * G + 13))
bild.save('assets/items/_tuerknopf.png')
