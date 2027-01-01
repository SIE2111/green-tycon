# Die Schlucht zwischen den Bergen bekommt aussen Felswaende bis zum Boden (Wunsch des Nutzers 1.1.2027): Ohne sie lag
# sie wie eine Platte auf den Bergen. Der Fels kommt aus dem Bild der Hochalm. Liest schlucht.png und hochalm.png
# (schlucht_schneiden.py, hochalm_schneiden.py) und schreibt schlucht_fels.png: gleiche Breite, unten RAND hoeher.
import os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
RAND = 120
TANNEN = [(985, 790, 0.95), (925, 815, 1.1), (1050, 785, 0.85)]
s = Image.open('assets/landschaft/schlucht.png').convert('RGBA')
h = Image.open('assets/landschaft/hochalm.png').convert('RGBA')
B, H = s.size


def vor(im):
    p = np.asarray(im).astype(float)
    p[..., :3] *= p[..., 3:] / 255
    return p


def sanft(punkte, n):
    x = [p[0] for p in punkte]
    return np.interp(n, x, [p[1] for p in punkte])


def wand(ziel, tiefe, quelle, hoch, spiegeln=False, dunkel=1.0):
    """Fels unter die Kante `ziel` (x, y) haengen. quelle = Oberkante im Hochalm-Bild, hoch = Hoehe des Felsens dort"""
    q = np.asarray(h).astype(float)
    bild = np.zeros((H + RAND, B, 4))
    x0, x1 = ziel[0][0], ziel[-1][0]
    xs = np.arange(x0, x1)
    f = (xs - x0) / (x1 - x0)
    if spiegeln:
        f = 1 - f
    qx = quelle[0][0] + f * (quelle[-1][0] - quelle[0][0])
    oben, qoben = sanft(ziel, xs), sanft(quelle, qx)
    t, qt = sanft(tiefe, xs), sanft(hoch, qx)
    for x, a, b, c, d, e in zip(xs, oben, t, qx, qoben, qt):
        ys = np.arange(int(a), min(H + RAND, int(a + b)))
        v = (ys - a) / b
        qy = d + v * e
        y0 = np.clip(qy.astype(int), 0, h.height - 2)
        g = (qy - y0)[:, None]
        cx = int(np.clip(c, 0, h.width - 2))
        gx = c - cx
        farbe = (q[y0, cx] * (1 - g) + q[y0 + 1, cx] * g) * (1 - gx) + (q[y0, cx + 1] * (1 - g) + q[y0 + 1, cx + 1] * g) * gx
        farbe[:, :3] *= dunkel
        farbe[:, 3] *= np.clip((1 - v) / 0.10, 0, 1)        # unten weich in den Boden
        bild[ys, int(x)] = farbe
    return Image.fromarray(np.clip(bild, 0, 255).astype('uint8'), 'RGBA')


# rechts: vom Ausgang der Schlucht bis zur Hochalm hinauf
rechts = wand([(800, 690), (900, 630), (1000, 585), (1100, 510), (1200, 440), (1300, 325), (1400, 240), (1462, 200)],
              [(800, 70), (900, 150), (1100, 250), (1300, 330), (1462, 330)],
              [(1400, 985), (1540, 925), (1640, 900), (1760, 850), (1870, 800)], [(1400, 260), (1540, 300), (1640, 340), (1870, 330)])
# links: kurze Wand ueber dem Geroell
links = wand([(0, 455), (100, 500), (200, 545), (240, 600)], [(0, 60), (80, 150), (170, 130), (240, 30)],
             [(1240, 995), (1300, 990), (1400, 985)], [(1240, 130), (1400, 180)], dunkel=0.95)
# die zackige, helle Kante der Platte weg: aussen ein Stueck abnehmen, aber nicht am Wasser
a = np.asarray(s.getchannel('A')).astype(float)
eng = np.asarray(s.getchannel('A').filter(ImageFilter.MinFilter(13)).filter(ImageFilter.GaussianBlur(1.5))).astype(float)
p = np.asarray(s).copy().astype(int)        # Rest vom Magenta am linken Rand
rosa = (p[..., 0] > p[..., 1] + 10) & (p[..., 2] > p[..., 1] + 2) & (np.arange(B)[None, :] < 340)
p[..., 0][rosa] = p[..., 1][rosa] + 4
p[..., 2][rosa] = p[..., 1][rosa] - 12
s2 = Image.fromarray(np.clip(p, 0, 255).astype('uint8'), 'RGBA')
s2.putalpha(Image.fromarray(np.minimum(a, eng).astype('uint8')))
g = Image.new('RGBA', (B, H + RAND), (0, 0, 0, 0))
g.alpha_composite(rechts)
g.alpha_composite(links)
g.alpha_composite(s2, (0, 0))
# rechts laeuft alles weich in die Felswand der Hochalm
p = np.asarray(g).astype(float)
p[..., 3] *= np.clip((1330 - np.arange(B)) / 110.0, 0, 1)[None, :] * np.clip(np.arange(B) / 22.0, 0, 1)[None, :]
g = Image.fromarray(p.astype('uint8'), 'RGBA')
# Tannen am Fuss der Wand, freigestellt aus dem Hochalm-Bild (die helle Wiese faellt weg)
t = np.asarray(h.crop((2183, 832, 2272, 1048))).astype(float)
t[..., 3] *= np.clip((150 - t[..., :3].mean(axis=2)) / 20.0, 0, 1)
yy, xx = np.mgrid[0:t.shape[0], 0:t.shape[1]]     # nur diese eine Tanne, die Nachbarn im Ausschnitt fallen weg
halb = np.where(yy < 182, 4 + yy / 182 * 42, 11)
t[..., 3] *= np.clip((halb - abs(xx - 48)) / 2.0, 0, 1) * np.clip((212 - yy) / 6.0, 0, 1)
tanne = Image.fromarray(t.astype('uint8'), 'RGBA')
for x, y, m in TANNEN:      # Fuss und Groesse
    n = tanne.resize((int(89 * m), int(216 * m)), Image.LANCZOS)
    if (x // 10) % 2:
        n = n.transpose(Image.FLIP_LEFT_RIGHT)
    g.alpha_composite(n, (int(x - n.width / 2), int(y - n.height)))
# Felsbrocken vor dem Stamm, der von einer Tanne der Hochalm unten hervorschaut
f = np.asarray(s.crop((386, 638, 458, 694))).astype(float)
yy, xx = np.mgrid[0:56, 0:72]
f[..., 3] *= np.clip((1 - ((xx - 36) / 34) ** 2 - ((yy - 28) / 26) ** 2) * 6, 0, 1)
stein = Image.fromarray(f.astype('uint8'), 'RGBA')
for x, y, m in [(722, 812, 1.2), (785, 808, 1.0), (752, 818, 1.5)]:
    n = stein.resize((int(72 * m), int(56 * m)), Image.LANCZOS)
    g.alpha_composite(n, (int(x - n.width / 2), int(y - n.height)))
g.save('assets/landschaft/schlucht_fels.png')
print(g.size)
