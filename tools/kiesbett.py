# Kiesbett der Gleise: zeichnet assets/boden/kiesbett.png (4 Kacheln lang, 1 Kachel breit, in der Laenge nahtlos).
# Der Rand besteht aus einzelnen Steinen, scripts/Kiesbett.gd legt den Streifen unter jedes Gleis.
import numpy as np
from PIL import Image

B, H, S = 1024, 256, 2            # fertige Groesse, doppelt gerechnet und dann verkleinert
z = np.random.default_rng(7)
abst = 11.0                       # mittlerer Abstand der Steine
nx, ny = int(B / abst), int(H / abst)
gx, gy = np.meshgrid(np.arange(nx), np.arange(ny))
px = ((gx + 0.5 * (gy % 2) + z.uniform(-.36, .36, gx.shape) + .5) * B / nx % B).ravel()
py = ((gy + z.uniform(-.36, .36, gy.shape) + .5) * H / ny).ravel()
n = len(px)
grund = np.array([[196, 184, 161], [178, 167, 146], [212, 201, 178], [188, 170, 142], [166, 157, 140], [202, 184, 155]], float)
farbe = 1.14 * grund[z.choice(6, n, p=[.28, .22, .16, .14, .1, .1])] + z.normal(0, 6, (n, 1))
kipp = z.uniform(-1, 1, (n, 2)) * 3.0
rand = abs(py / H - .5)          # 0 = Gleismitte, 0.5 = ganz aussen
da = z.random(n) > np.clip((rand - .385) / .10, 0, 1) ** .8
klein = np.clip((rand - .40) / .10, 0, 1)

X, Y = (np.arange(B * S) + .5) / S, (np.arange(H * S) + .5) / S
bild = np.zeros((H * S, B * S, 4))
for i0 in range(0, B * S, 64):    # Streifen fuer Streifen, nur Steine in der Naehe
    xs = X[i0:i0 + 64]
    dxm = (px - xs.mean() + B / 2) % B - B / 2
    nah = np.where(abs(dxm) < 16 + 40)[0]
    dx = (px[nah][None, :] - xs[:, None] + B / 2) % B - B / 2
    dy = py[nah][None, :] - Y[:, None]
    d = np.sqrt(dx[None] ** 2 + dy[:, None] ** 2)
    o = np.argpartition(d, 1, axis=2)[:, :, :2]
    dd = np.take_along_axis(d, o, 2)
    dreh = dd[..., 0] > dd[..., 1]
    a = np.where(dreh, o[..., 1], o[..., 0])
    fuge = abs(dd[..., 1] - dd[..., 0])
    s = nah[a]
    ddx = np.take_along_axis(np.broadcast_to(dx[None], d.shape), a[..., None], 2)[..., 0]
    ddy = np.take_along_axis(np.broadcast_to(dy[:, None], d.shape), a[..., None], 2)[..., 0]
    # Licht von oben links, jeder Stein etwas anders gekippt
    hell = (ddx + ddy) * 2.6 + kipp[s, 0] * ddx + kipp[s, 1] * ddy
    c = farbe[s] + np.clip(hell, -34, 34)[..., None]
    f = np.clip((fuge - .9) / 1.4, 0, 1)[..., None]
    c = c * f + np.array([138, 124, 103]) * (1 - f)
    v = abs(Y / H - .5)[:, None, None]
    c = c * (1 - .12 * np.clip((v - .33) / .10, 0, 1))                       # Boeschung dunkler
    mitte = np.clip((.20 - v) / .06, 0, 1) * .10                             # zwischen den Schienen etwas brauner
    c = c * (1 - mitte) + np.array([158, 134, 103]) * mitte
    deck = da[s] & (fuge > klein[s] * 3.2)
    bild[:, i0:i0 + 64, :3] = c
    bild[:, i0:i0 + 64, 3] = deck * 255.0
al = bild[..., 3:] / 255
def kl(a): return a.reshape(H, S, B, S, -1).mean((1, 3))
a = kl(al); rgb = kl(bild[..., :3] * al) / np.maximum(a, 1e-3)
# weicher, dunkler Boden unter den losen Steinen
v = abs((np.arange(H) + .5) / H - .5)[:, None, None]
bod = np.clip((.48 - v) / .07, 0, 1) * .55
aus = a + bod * (1 - a)
rgb = (rgb * a + np.array([150, 136, 108]) * bod * (1 - a)) / np.maximum(aus, 1e-3)
Image.fromarray(np.clip(np.concatenate([rgb, aus * 255], 2), 0, 255).astype('uint8'), 'RGBA').save('assets/boden/kiesbett.png', optimize=True)
