# Bilder fuer Glasfaser und Videoanruf (docs/glasfaser_bogen.md): bogen_G1 bis G4 aus assets/bogen_roh ausschneiden
# Der magentafarbene Bildschirm wird durchsichtig; seine Punkte stehen in scripts/Videoanruf.gd (die Ausgabe zeigt sie)
import os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
ROH = "assets/bogen_roh/bogen_%s.jpg"

def dicker(m, n):
    return np.asarray(Image.fromarray((m * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(2 * n + 1))) > 0

def flaechen(m):   # zusammenhaengende Flaechen: Nummer je Punkt und Groesse (nur solche, die ein grobes Gitter treffen)
    b = Image.fromarray(m.astype(np.int32), "I")
    d = np.array(b); nr = 1; gr = {}
    for y in range(0, m.shape[0], 8):
        for x in range(0, m.shape[1], 8):
            if d[y, x] == 1:
                nr += 1
                ImageDraw.floodfill(b, (x, y), nr)
                d = np.array(b); gr[nr] = int((d == nr).sum())
    return d, gr

def frei(im, loch=400):   # weisser Grund und groessere weisse Loecher weg, weiche Kante
    a = np.asarray(im.convert("RGB")).astype(float)
    hell = a.min(2)
    lab, gr = flaechen(hell > 236)
    weg = np.isin(lab, [i for i in gr if gr[i] > loch])
    saum = dicker(weg, 3) & ~weg
    al = np.where(weg, 0.0, np.where(saum, np.clip((245 - hell) / 130, 0, 1), 1.0))
    f = np.where(al[..., None] > 0.02, (a - 255 * (1 - al[..., None])) / np.maximum(al[..., None], 0.02), 0)
    return np.dstack([np.clip(f, 0, 255), al * 255]).astype(np.uint8)

def rahmen(b):
    y, x = np.where(b[..., 3] > 40)
    return x.min(), y.min(), x.max() + 1, y.max() + 1

for bogen, name in (("G1", "buergermeister"), ("G2", "tycoon")):
    Image.open(ROH % bogen).convert("RGB").resize((1280, 720), Image.LANCZOS).save("assets/anruf_%s.png" % name)

b = frei(Image.open(ROH % "G3"))
r, g, bl = (b[..., i].astype(int) for i in range(3))
mag = (np.minimum(r, bl) - g > 60)
mag = dicker(mag, 2)
y, x = np.where(mag)
schirm = (x.min(), y.min(), x.max() + 1, y.max() + 1)
b[schirm[1]:schirm[3], schirm[0]:schirm[2], 3] = 0
k = rahmen(b)
m = 1000 / (k[2] - k[0])
im = Image.fromarray(b).crop(k)
im = im.resize((1000, round(im.height * m)), Image.LANCZOS)
im.save("assets/flachbildschirm.png")
print("flachbildschirm", im.size, "Bild im Rahmen", [round((v - k[i % 2]) * m) for i, v in enumerate(schirm)])

b = frei(Image.open(ROH % "G4"))
h = b.shape[1] // 2
for teil, name in ((b[:, :h], "glasfaser_kasten"), (b[:, h:], "kabelrolle")):
    lab, gr = flaechen(teil[..., 3] > 40)
    teil = teil.copy(); teil[~dicker(lab == max(gr, key=gr.get), 2), 3] = 0
    im = Image.fromarray(teil).crop(rahmen(teil)); im.thumbnail((220, 220), Image.LANCZOS)
    im.save("assets/landschaft/%s.png" % name); print(name, im.size)
