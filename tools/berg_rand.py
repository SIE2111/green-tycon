"""Berg-Bild: der gerade Rand der Wiese unter dem Berg wird unregelmaessig und weich (Wunsch des Nutzers 22.12.2026).
Nur die beiden vorderen (unteren) Kanten der Raute, der Berg selbst bleibt.
Liest assets/gebaeude_roh/berg_original.png, schreibt assets/landschaft/berg.png.
Aufruf: python tools/berg_rand.py"""
import math, random
import numpy as np
from PIL import Image

QUELLE = "assets/gebaeude_roh/berg_original.png"
ZIEL = "assets/landschaft/berg.png"
BAND = 34.0      # so weit (Bildpunkte) reicht das Ausfransen hinein
WEICH = 10.0     # weicher Uebergang

im = Image.open(QUELLE).convert("RGBA")
a = np.array(im).astype(np.float32)
alpha = a[..., 3] > 20
h, w = alpha.shape
ys, xs = np.nonzero(alpha)
cx = (xs.min() + xs.max()) / 2.0
cy = ys[xs == xs.min()].mean()
hb, hh = (xs.max() - xs.min()) / 2.0, ys.max() - cy
yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
nd = np.abs(xx - cx) / hb + np.abs(yy - cy) / hh
dist = (1.0 - nd) / math.sqrt(1.0 / hb ** 2 + 1.0 / hh ** 2)   # Abstand zur Kante in Bildpunkten

# Rauschen entlang der Kante: mehrere Wellen und etwas Koernung
random.seed(7)
t = xx / w
rausch = np.zeros_like(dist)
for f, amp in [(4, 0.35), (9, 0.25), (19, 0.18), (41, 0.12)]:
    rausch += amp * np.sin(t * f * math.tau + random.uniform(0, math.tau))
korn = Image.fromarray((np.random.RandomState(3).rand(h // 5 + 1, w // 5 + 1) * 255).astype(np.uint8)).resize((w, h), Image.BICUBIC)
rausch += (np.array(korn).astype(np.float32) / 255.0 - 0.5) * 0.7
grenze = np.clip(BAND * (0.5 + 0.5 * rausch), 3.0, BAND * 1.4)
neu = np.clip((dist - grenze) / WEICH, 0.0, 1.0)
# nur unterhalb der Ecken (vordere Kanten); zu den Ecken hin sanft auslaufen
unten = np.clip((yy - (cy - 25.0)) / 35.0, 0.0, 1.0)
unten = np.maximum(unten, np.clip((np.abs(xx - cx) - hb * 0.62) / 40.0, 0.0, 1.0))   # hintere Kanten nur an den Ecken
neu = 1.0 - (1.0 - neu) * unten
a[..., 3] = a[..., 3] * neu
Image.fromarray(a.astype(np.uint8)).save(ZIEL)
print("fertig:", ZIEL)
