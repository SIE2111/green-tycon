# Bogen B5 (Hochalm mit Eisenbahntunnel, docs/hochalm_bogen.md) -> assets/landschaft/hochalm.png und hochalm_tunnel.png
# (Mauer und Fels rund um die Oeffnung, im Spiel vor den Waggons). Beide werden gespiegelt: Das Gleis kommt vorne links heraus. Alle Punkte sind im 1932er Bild abgelesen.
# Aufruf im Projektordner: python tools/hochalm_schneiden.py     danach im Spiel importieren
import os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
import tunnel_breit

os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
im = Image.open('assets/bogen_roh/bogen_B5.jpg').convert('RGB')
F = im.width / 1932.0
M, U, HB, HH = 980.0, 1690.0, 922.0, 461.0      # Mitte, vorderste Ecke, halbe Breite, halbe Hoehe der Raute (so liegen beide Gleise in der Oeffnung)
G = 18
a = np.asarray(im).astype(float)
hell = a.min(axis=2)
schwelle = Image.fromarray(((hell > 240) * 255).astype('uint8'), 'L').copy()
for ecke in [(0, 0), (im.width - 1, 0), (0, im.height - 1), (im.width - 1, im.height - 1)]:
    if schwelle.getpixel(ecke) == 255:
        ImageDraw.floodfill(schwelle, ecke, 128)
aussen = np.asarray(schwelle) == 128
drin = Image.fromarray(((~aussen) * 255).astype('uint8'), 'L').filter(ImageFilter.MedianFilter(5))
alpha = np.asarray(drin.filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(1.0))).astype(float) / 255
y = np.arange(a.shape[0])[:, None] / F
x = np.arange(a.shape[1])[None, :] / F
# weisse Luecken zwischen den Tannen an den Seiten
luecke = (hell > 222) & (a.max(axis=2) - hell < 14) & ((x < 480) | (x > 1470))
luecke = Image.fromarray((luecke * 255).astype('uint8'), 'L').filter(ImageFilter.MaxFilter(3)).filter(ImageFilter.GaussianBlur(1))
alpha *= 1 - np.asarray(luecke).astype(float) / 255
# die Wiese am Rand laeuft weich aus
saum = np.clip((np.asarray(drin.filter(ImageFilter.GaussianBlur(16 * F))).astype(float) / 255 - 0.66) * 3.0, 0, 1)
unten = np.clip((y - 1215) / 40.0, 0, 1)
blass = np.clip((225 - hell) / 90.0, 0, 1)
alpha *= 1 - unten * (1 - np.clip(saum + 0.35 * blass * saum, 0, 1))
farbe = np.clip(np.where(alpha[..., None] > 0.05, (a - 255 * (1 - alpha[..., None])) / np.maximum(alpha[..., None], 0.05), a), 0, 255)


def maske(punkte, weich):
    m = Image.new('L', im.size, 0)
    ImageDraw.Draw(m).polygon([(px * F, py * F) for px, py in punkte], fill=255)
    return np.asarray(m.filter(ImageFilter.GaussianBlur(weich * F))).astype(float) / 255


OEFFNUNG = [(1313, 1424), (1314, 1380), (1317, 1345), (1326, 1318), (1340, 1300), (1356, 1290), (1371, 1287), (1384, 1292), (1396, 1308), (1404, 1330), (1410, 1360), (1411, 1391)]
# vor der Mauer liegen die echten Gleise, im Tunnel verschwinden sie nach hinten im Dunkeln
weg = maske([(1313, 1424), (1411, 1389), (1500, 1414), (1660, 1470), (1500, 1540)], 2.0)
boden = maske([(1313, 1424), (1314, 1354), (1411, 1396), (1411, 1391)], 1.0)
tief = ((x - M) / HB + (y - U + HH) / HH + 1) * G / 2       # x-Kachel jedes Bildpunkts
innen = boden * np.clip((tief - 14.4) / 1.8, 0, 1)
alpha_berg = alpha * (1 - np.maximum(weg, innen))


def zuschnitt(arr):
    r = Image.fromarray(arr.astype('uint8'), 'RGBA').crop((int((M - HB) * F), int(400 * F), int((M + HB) * F), int((U + 20) * F)))
    return r.resize((2304, round(r.height * 2304 / r.width)), Image.LANCZOS).transpose(Image.FLIP_LEFT_RIGHT)




def fertig(px, py):   # 1932er Bild -> Punkt im fertigen (gespiegelten) Bild
    k = 2304 / (2 * HB)
    return (M + HB - px) * k, (py - 400) * k


# Zwei Portale (Wunsch des Nutzers 1.1.2027): schmal, mittig auf dem einen Gleis, und breit, mittig zwischen zwei Gleisen
# (tools/tunnel_breit.py). schieb = entlang der Mauer, 82 Punkte je Kachel quer zum Gleis
UM = [fertig(*p) for p in [(1215, 1230), (1330, 1190), (1445, 1190), (1470, 1300), (1470, 1375), (1455, 1398), (1411, 1400), (1313, 1434), (1240, 1440), (1190, 1330)]]
rand = maske([(1215, 1230), (1330, 1190), (1445, 1190), (1470, 1300), (1470, 1375), (1411, 1391), (1313, 1424), (1300, 1428), (1240, 1435), (1190, 1330)], 1.0) * (1 - maske(OEFFNUNG, 0.6))
for endung, PORTAL in [('', dict(cx=675.0, cy=1259.0, steig=0.28, breit=1.0, hoch=1.0, schieb=37.0)),
                       ('_breit', dict(cx=675.0, cy=1259.0, steig=0.28, breit=1.65, hoch=1.14, schieb=-12.0))]:
    g = tunnel_breit.setze(zuschnitt(np.dstack([farbe, alpha_berg * 255])), UM, **PORTAL)
    g.save('assets/landschaft/hochalm%s.png' % endung)
    v = tunnel_breit.strecke(zuschnitt(np.dstack([farbe, rand * alpha * 255])), **PORTAL)
    box = v.getbbox()
    v.crop(box).save('assets/landschaft/hochalm_tunnel%s.png' % endung)
    print('hochalm', endung, g.size, 'Ecke unten', (1152, round((U - 400) * 2304 / (2 * HB))), 'TUNNEL_ECKE', (box[0] - 1152, box[1] - round((U - 400) * 2304 / (2 * HB))))


def kachel(px, py):
    dx, dy = (px - M) / HB, (py - U + HH) / HH
    return round((1 + dy - dx) * G / 2, 2), round((dx + dy + 1) * G / 2, 2)   # schon gespiegelt


for name, px, py in [('Portal', 1362, 1407), ('Terrasse 1', 738, 807), ('Terrasse 2', 1166, 807), ('Terrasse 3', 738, 1015), ('Terrasse 4', 1140, 1015)]:
    print(name, kachel(px, py))
