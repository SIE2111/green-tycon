# Zeichnet den hinteren Tunneleingang (assets/landschaft/gebirge_tunnel_hinten.png): Man sieht ihn von aussen,
# also eine gemauerte Wand, ein Grasdach und den Rahmen am Ende. Die Strasse laeuft dahinter hinein.
import os
import random
from PIL import Image, ImageDraw, ImageFilter

os.chdir(os.path.join(os.path.dirname(__file__), '..'))
random.seed(5)
SS = 4
W, H = 320, 330
NULL = (180, 250)      # hier liegt Kachel (0, 17) am Boden; Berg.gd setzt das Bild danach
LINIE = (38, 38, 36)

def p(x, y, z=0.0):
    return ((NULL[0] + (x - (y - 17)) * 64) * SS, (NULL[1] + (x + (y - 17)) * 32 - z) * SS)

im = Image.new('RGBA', (W * SS, H * SS), (0, 0, 0, 0))
d = ImageDraw.Draw(im)

def flaeche(punkte, farbe, dick=1.6):
    d.polygon(punkte, fill=farbe)
    d.line(punkte + [punkte[0], punkte[1]], fill=LINIE, width=round(dick * SS), joint='curve')

def mauer(x0, x1, y, hoch, reihe, stein, ton):
    """Wand in x-Richtung: Reihen von Steinen, jeder etwas anders gefaerbt"""
    d.polygon([p(x0, y), p(x1, y), p(x1, y, hoch), p(x0, y, hoch)], fill=ton)
    z, r = 0.0, 0
    while z < hoch - 0.5:
        oben = min(hoch, z + reihe)
        x = x0 - (stein / 2 if r % 2 else 0)
        while x < x1:
            a, b = max(x, x0), min(x + stein, x1)
            if b - a > 0.02:
                h = random.randint(-9, 9)
                d.polygon([p(a, y, z), p(b, y, z), p(b, y, oben), p(a, y, oben)], fill=tuple(c + h for c in ton))
                if random.random() < 0.75:
                    d.line([p(b, y, z + 1), p(b, y, oben - 1)], fill=(92, 91, 86), width=SS)
            x += stein
        if random.random() < 0.95:
            d.line([p(x0, y, oben), p(x1, y, oben)], fill=(92, 91, 86), width=SS)
        z, r = oben, r + 1
    d.line([p(x0, y), p(x1, y), p(x1, y, hoch), p(x0, y, hoch), p(x0, y)], fill=LINIE, width=round(1.6 * SS), joint='curve')

L, R, HOCH = -1.75, 1.0, 74
# Dach mit Wiese vom Berg
wiese = Image.open('assets/landschaft/gebirge.png').convert('RGB').crop((1010, 1090, 1230, 1310)).resize((330 * SS, 330 * SS), Image.LANCZOS)
dach = [p(L, 15.85, HOCH), p(R, 15.85, HOCH), p(R, 17.1, HOCH), p(L, 17.1, HOCH)]
m = Image.new('L', im.size, 0)
ImageDraw.Draw(m).polygon(dach, fill=255)
gras = Image.new('RGB', im.size)
for gx in range(0, im.width, wiese.width):
    for gy in range(0, im.height, wiese.height):
        gras.paste(wiese, (gx, gy))
mauer(L, R, 17.1, HOCH, 11, 0.36, (158, 156, 146))
im.paste(gras, (0, 0), m)
d.line(dach + [dach[0]], fill=LINIE, width=round(1.4 * SS), joint='curve')
# Grashalme haengen ueber die Mauer
for i in range(150):
    x = random.uniform(L + 0.1, R)
    a = p(x, 17.1, HOCH + random.uniform(0, 3))
    d.line([a, (a[0] + random.uniform(-3, 3) * SS, a[1] + random.uniform(4, 10) * SS)], fill=random.choice([(118, 140, 62), (98, 122, 54), (138, 156, 74), (70, 88, 42)]), width=round(1.5 * SS))
# Rahmen am Eingang: dicker, hoeher, mit Decksteinen wie vorne
E0, E1, EH = L - 0.32, L, 92
mauer(E0, E1, 17.28, EH, 13, 0.32, (176, 173, 160))
flaeche([p(E1, 17.1), p(E1, 17.28), p(E1, 17.28, EH), p(E1, 17.1, EH)], (196, 192, 178), 1.0)
flaeche([p(E1, 15.7, EH), p(E1, 17.28, EH), p(E1, 17.28, HOCH), p(E1, 15.7, HOCH)], (196, 192, 178))
for i in range(1, 4):
    y = 15.7 + i * 0.395
    d.line([p(E1, y, HOCH + 1), p(E1, y, EH)], fill=(92, 91, 86), width=SS)
c0, c1, y0, y1 = E0 - 0.07, E1 + 0.07, 15.6, 17.36
flaeche([p(c0, y1, EH), p(c1, y1, EH), p(c1, y1, EH + 9), p(c0, y1, EH + 9)], (186, 183, 170))
flaeche([p(c1, y0, EH), p(c1, y1, EH), p(c1, y1, EH + 9), p(c1, y0, EH + 9)], (205, 201, 187))
flaeche([p(c0, y0, EH + 9), p(c1, y0, EH + 9), p(c1, y1, EH + 9), p(c0, y1, EH + 9)], (222, 218, 204))
for i in range(1, 4):
    y = y0 + i * (y1 - y0) / 4
    d.line([p(c0, y, EH + 9), p(c1, y, EH + 9), p(c1, y, EH)], fill=(110, 108, 100), width=SS)
# Grasbueschel und Steine am Fuss
for i in range(110):
    x = random.uniform(E0, R)
    a = p(x, 17.32 if x < E1 else 17.14, -2)
    d.line([a, (a[0] + random.uniform(-3, 3) * SS, a[1] - random.uniform(4, 11) * SS)], fill=random.choice([(118, 140, 62), (98, 122, 54), (70, 88, 42)]), width=round(1.4 * SS))
im = im.resize((W, H), Image.LANCZOS)
im.save('assets/landschaft/gebirge_tunnel_hinten.png')
print('fertig', im.getbbox())
