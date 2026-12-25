"""assets/max.png: Die weissen Sohlen der Turnschuhe wurden beim Freistellen mit entfernt, es blieb nur ein Rand.
Fuellt sie wieder. Aufruf (im Projektordner):  python tools/max_sohlen.py"""
import numpy as np
from collections import deque
from PIL import Image, ImageFilter

im = Image.open("assets/max.png").convert("RGBA")
a = np.array(im)
h = a.shape[0]
oben = h - 62                       # nur die Schuhe
voll = Image.fromarray(((a[oben:, :, 3] > 90) * 255).astype(np.uint8), "L")
rand = Image.new("L", (voll.width + 16, voll.height + 16), 0)
rand.paste(voll, (8, 8))
zu = np.asarray(rand.filter(ImageFilter.MaxFilter(9)).filter(ImageFilter.MinFilter(9))) > 0   # Luecken im Rand schliessen
aussen = np.zeros(zu.shape, bool)
q = deque([(0, 0)])
aussen[0, 0] = True
while q:                            # alles, was man von aussen nicht erreicht, gehoert zum Schuh
    y, x = q.popleft()
    for v, u in ((y + 1, x), (y - 1, x), (y, x + 1), (y, x - 1)):
        if 0 <= v < zu.shape[0] and 0 <= u < zu.shape[1] and not zu[v, u] and not aussen[v, u]:
            aussen[v, u] = True
            q.append((v, u))
schuh = (~aussen)[8:-8, 8:-8]
loch = schuh & (a[oben:, :, 3] < 200)
teil = a[oben:]
alt = teil[loch].astype(float)
d = alt[:, 3:4] / 255.0
teil[loch, :3] = (alt[:, :3] * d + np.array([232, 231, 226]) * (1 - d)).round().astype(np.uint8)
teil[loch, 3] = 255
# Heller Rest vom alten Untergrund rund um die Schuhe: wird zum weichen Schatten
rgb = teil[..., :3].astype(int)
grau = (rgb.max(2) - rgb.min(2) < 24) & (rgb.mean(2) > 160) & (rgb.mean(2) < 224) & (teil[..., 3] > 0)
nah = np.asarray(Image.fromarray(((teil[..., 3] < 40) * 255).astype(np.uint8), "L").filter(ImageFilter.MaxFilter(9))) > 0
rest = grau & nah
teil[rest] = (45, 35, 25, 70)
Image.fromarray(a, "RGBA").save("assets/max.png")
print(int(rest.sum()), "Pixel Untergrund")
print(int(loch.sum()), "Pixel gefuellt")
