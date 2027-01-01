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


# Im Tunnel laufen die Gleise gerade weiter und verschwinden im Dunkeln (Meldung des Nutzers 1.1.2027: die linke Mauer
# schnitt in die Schienen). Der Boden folgt deshalb der Richtung des Gleises (2 nach rechts, 1 nach oben), nicht der gemalten Kante.
def boden_im_tunnel(g, m):
    def vor(p):   # wie tunnel_breit.strecke
        a, e = 1 / m['breit'], 1 / m['hoch']
        c = m['cx'] - (m['cx'] + m['schieb']) * a
        d = m['steig'] * (a - e)
        f = m['cy'] + m['steig'] * (c - m['cx']) - m['cy'] * e + m['steig'] * m['cx'] * e
        X = (p[0] - c) / a
        return X, (p[1] - d * X - f) / e
    o = [vor(fertig(*p)) for p in OEFFNUNG]
    rechts, links = o[0], o[-1]
    def bild(punkte):
        b = Image.new('L', g.size, 0)
        ImageDraw.Draw(b).polygon(punkte, fill=255)
        return np.asarray(b.filter(ImageFilter.GaussianBlur(0.8))).astype(float) / 255
    yy, xx = np.mgrid[0:g.height, 0:g.width].astype(float)
    offen = bild(o)
    unter = np.clip(yy - (links[1] + 2 - 0.5 * (xx - links[0])) + 0.5, 0, 1) * offen
    mund = links[1] + (rechts[1] - links[1]) / (rechts[0] - links[0]) * (xx - links[0])
    tiefe = np.clip((mund - yy) / 95.0, 0, 1)
    p = np.asarray(g).astype(float)
    dunkel = np.array([27, 27, 31, 255.0])
    b = np.zeros_like(p)
    b[..., :3] = dunkel[:3]
    b[..., 3] = 255 * (0.42 + 0.56 * tiefe ** 0.8)
    # Kante zwischen Wand und Boden
    kante = np.clip(1.6 - np.abs(yy - (links[1] + 2 - 0.5 * (xx - links[0]))) / 1.4, 0, 1) * offen
    q = p * (1 - unter[..., None]) + b * unter[..., None]
    q[..., :3] = q[..., :3] * (1 - kante[..., None] * 0.75) + 18 * kante[..., None] * 0.75
    q[..., 3] = np.maximum(q[..., 3], 255 * kante)
    return Image.fromarray(np.clip(q + 0.5, 0, 255).astype('uint8'), 'RGBA')


# Zwei Portale (Wunsch des Nutzers 1.1.2027): schmal, mittig auf dem einen Gleis, und breit, mittig zwischen zwei Gleisen
# (tools/tunnel_breit.py). schieb = entlang der Mauer, 82 Punkte je Kachel quer zum Gleis
UM = [fertig(*p) for p in [(1215, 1230), (1330, 1190), (1445, 1190), (1470, 1300), (1470, 1375), (1455, 1398), (1411, 1400), (1313, 1434), (1240, 1440), (1190, 1330)]]
rand = maske([(1215, 1230), (1330, 1190), (1445, 1190), (1470, 1300), (1470, 1375), (1411, 1391), (1313, 1424), (1300, 1428), (1240, 1435), (1190, 1330)], 1.0) * (1 - maske(OEFFNUNG, 0.6))
for endung, PORTAL in [('', dict(cx=675.0, cy=1259.0, steig=0.28, breit=1.0, hoch=1.0, schieb=37.0)),
                       ('_breit', dict(cx=675.0, cy=1259.0, steig=0.28, breit=1.9, hoch=1.2, schieb=8.0))]:
    g = tunnel_breit.setze(zuschnitt(np.dstack([farbe, alpha_berg * 255])), UM, **PORTAL)
    g = boden_im_tunnel(g, PORTAL)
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
