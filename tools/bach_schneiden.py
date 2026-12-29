# Schneidet Bogen B1 (docs/bach_bogen.md): fuenf Streifen auf Magenta -> Bachufer, Steg und drei Gelaender
import os
import numpy as np
from PIL import Image

os.chdir(os.path.join(os.path.dirname(__file__), '..'))
im = np.asarray(Image.open('assets/bogen_roh/bogen_B1.jpeg').convert('RGB')).astype(float)
r, g, b = im[..., 0], im[..., 1], im[..., 2]
mag = np.clip((np.minimum(r, b) - g) / 200.0, 0, 1)      # 1 = reines Magenta
voll = mag < 0.35
zeilen = voll.mean(axis=1) > 0.12
grenzen, an = [], None
for y, z in enumerate(np.append(zeilen, False)):
    if z and an is None:
        an = y
    elif not z and an is not None:
        if y - an > 8:
            grenzen.append([an, y])
        an = None
# Pfosten unter dem Steg gehoeren noch dazu
streifen = []
for a, e in grenzen:
    if streifen and a - streifen[-1][1] < 26:
        streifen[-1][1] = e
    else:
        streifen.append([a, e])
print(streifen)
ZIEL = [('assets/boden/bachufer.png', (512, 64)), ('assets/boden/steg.png', None), ('assets/verkehr/gelaender_stein.png', None),
        ('assets/verkehr/gelaender_stahl.png', None), ('assets/verkehr/gelaender_holz.png', None)]
for i, (ziel, _) in enumerate(ZIEL):
    a, e = streifen[i]
    if i >= 2:   # duenne Pfosten unten mitnehmen
        while e < len(voll) - 1 and voll[e].any():
            e += 1
        while a > 0 and voll[a - 1].any():
            a -= 1
    x = np.where(voll[a:e].mean(axis=0) > 0.1)[0]
    s, m = im[a:e, x[0]:x[-1] + 1], mag[a:e, x[0]:x[-1] + 1]
    if i == 0:   # nur die Mitte, ohne Rand
        h = s.shape[0]
        s, m = s[int(h * 0.12):int(h * 0.88)], m[int(h * 0.12):int(h * 0.88)] * 0
    alpha = np.clip(1.0 - (m - 0.08) / 0.75, 0, 1)
    farbe = np.where(alpha[..., None] > 0.02, (s - np.array([255, 0, 255]) * (1 - alpha[..., None])) / np.maximum(alpha[..., None], 0.02), 90)
    # Rest von Magenta am Rand wegnehmen
    f = np.clip(farbe, 0, 255)
    ueber = np.clip(np.minimum(f[..., 0], f[..., 2]) - f[..., 1] - 12, 0, 255)
    f[..., 0] -= ueber
    f[..., 2] -= ueber
    aus = Image.fromarray(np.dstack([f, alpha * 255]).astype('uint8'), 'RGBA')
    print(ziel, aus.size)
    if i == 0:   # links und rechts nahtlos
        aus = aus.convert('RGB').resize((1024, 128), Image.LANCZOS)
        p = np.asarray(aus).astype(float)
        n = 96
        w = np.linspace(0, 1, n)[None, :, None]
        p[:, :n] = p[:, :n] * w + p[:, -n:] * (1 - w)
        p = p[:, :-n]
        # sechs versetzte Lagen untereinander, weich ueberblendet: eine quadratische Flaeche, die sich nach allen Seiten wiederholt
        n, h, breit = 40, 128, p.shape[1]
        lage = h - n
        g = np.zeros((lage * 10, breit, 3))
        gew = np.zeros((lage * 10, 1, 1))
        for k in range(10):
            q = np.roll(p, k * 337, axis=1)
            q = q[:, ::-1] if k % 2 else q
            for y in range(h):
                w1 = min(1.0, (y + 1) / n, (h - y) / n)
                g[(k * lage + y) % len(g)] += q[y] * w1
                gew[(k * lage + y) % len(g)] += w1
        aus = Image.fromarray((g / gew).astype('uint8')).resize((512, 512), Image.LANCZOS)
    else:
        aus.thumbnail((640, 640), Image.LANCZOS)
    aus.save(ziel)
