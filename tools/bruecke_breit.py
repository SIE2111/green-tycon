# Die Steinbruecke war schmaler als die Strasse (Meldung 1.1.2027): Hinter der Fahrbahn wird in jeder Spalte ein
# Streifen eingesetzt, alles davor rueckt gleich weit nach unten. Bei dieser Schraegsicht ist das dasselbe wie breiter
# bauen, nichts wird verzerrt. Dann bekommt die Fahrbahn neue Rand- und Mittellinien. Laeuft je Bild nur einmal.
import numpy as np
from PIL import Image, PngImagePlugin

PFAD = "assets/landschaft/bruecke_stein.png"
BREITER = 64   # Bildpunkte
MITTE = [(100, 75), (440, 150), (900, 241), (1050, 282), (1400, 410), (1550, 484), (1900, 670), (2300, 880)]   # wie TileWorld.STEIN_MITTE vorher

im = Image.open(PFAD)
if im.info.get("breit"):
    raise SystemExit("schon verbreitert")
a = np.array(im.convert("RGBA"))
h, w = a.shape[:2]
xs, ys = zip(*MITTE)
c = np.interp(np.arange(w), xs, ys)
c[:100] = ys[0] + (np.arange(100) - 100) * (ys[1] - ys[0]) / (xs[1] - xs[0])
c[2300:] = ys[-1] + (np.arange(2300, w) - 2300) * (ys[-1] - ys[-2]) / (xs[-1] - xs[-2])

def grau_maske(t):
    r, g, b, al = [t[..., i].astype(int) for i in range(4)]
    return (al > 250) & (abs(r - g) < 12) & (abs(g - b) < 14) & (g > 105) & (g < 185)

probe = []
for x in range(600, 1900, 7):
    y = int(c[x])
    st = a[y - 30:y - 8, x]
    probe.extend(st[grau_maske(st)])
grau = np.median(np.array(probe), axis=0).astype(np.uint8)

neu = np.zeros((h + BREITER, w, 4), np.uint8)
rng = np.random.default_rng(1)
for x in range(w):
    s = int(np.clip(c[x] - 54, 0, h - 1))
    neu[:s, x] = a[:s, x]
    neu[s + BREITER:, x] = a[s:, x]
    quelle = a[s, x]
    if 100 <= x < 2300:
        neu[s:s + BREITER, x] = (grau[0], grau[1], grau[2], 255)
    else:   # an den Enden Wiese und Rand weiterziehen
        neu[s:s + BREITER, x] = quelle

# Die ganze Fahrbahn gleichmaessig grau: so verschwinden alte Linien, der alte Rand und jede Naht. Laternen, Gelaender
# und Blumen sind dunkel oder bunt und bleiben.
r, g, b, al = [neu[..., i].astype(int) for i in range(4)]
bunt = np.maximum(np.maximum(r, g), b) - np.minimum(np.minimum(r, g), b)
flach = (al > 250) & (bunt < 30) & (g > 95)
rausch = rng.integers(-2, 3, (h + BREITER, w))
frei = np.zeros((h + BREITER, w), bool)
for x in range(110, 2290):
    oben = int(c[x] - 54 + 5)
    unten = int(c[x] + BREITER + 34)
    for y in range(max(0, oben), min(h + BREITER, unten)):
        naht = c[x] - 54 + BREITER - 5 <= y <= c[x] - 54 + BREITER + 9 and g[y, x] <= 95 and bunt[y, x] < 45   # alter Randstein
        if flach[y, x] or naht:
            neu[y, x, :3] = np.clip(grau[:3].astype(int) + rausch[y, x], 0, 255)
            frei[y, x] = True

def strich(x, y, dick, farbe):
    for yy in range(int(y), int(y) + dick):
        if 0 <= yy < h + BREITER and frei[yy, x]:
            neu[yy, x, :3] = farbe

for x in range(110, 2290):
    strich(x, c[x] - 54 + 11, 4, (226, 214, 208))
    if x % 68 < 38:
        strich(x, c[x] + BREITER / 2 - 3, 6, (232, 232, 228))

info = PngImagePlugin.PngInfo()
info.add_text("breit", "1")
Image.fromarray(neu).save(PFAD, pnginfo=info)
print(w, h + BREITER)
