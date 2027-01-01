# Bogen U1 (Ueberfuehrung) und SW1 (Schlucht mit Wehr; gleiche Lage wie S8) -> assets/landschaft/ueberfuehrung.png und schlucht.png
# Magenta wird herausgerechnet, auch zwischen den Gelaenderstaeben. Prompts: docs/ueberfuehrung_bogen.md, docs/schlucht_bogen.md
import glob
import numpy as np
from PIL import Image

import sys
# Nur die genannten schneiden (python tools/schlucht_schneiden.py unterfuehrung): Die anderen Bilder wurden danach noch bearbeitet
for quelle, ziel in [('bogen_U1', 'ueberfuehrung'), ('bogen_SW1', 'schlucht'), ('bogen_U2', 'unterfuehrung')]:
    if ziel not in sys.argv[1:]:
        continue
    p = np.asarray(Image.open(glob.glob('assets/bogen_roh/%s.*g' % quelle)[0]).convert('RGB')).astype(float)
    r, g, b = p[..., 0], p[..., 1], p[..., 2]
    m = np.clip((np.minimum(r, b) - g - 20) / 180.0, 0, 1)      # Anteil Magenta
    a = 1 - m
    farbe = (p - m[..., None] * np.array([250.0, 0.0, 250.0])) / np.maximum(a, 0.05)[..., None]
    farbe = np.clip(farbe, 0, 255)
    rest = np.maximum(np.minimum(farbe[..., 0], farbe[..., 2]) - farbe[..., 1] - 12, 0)   # Rosa-Saum
    farbe[..., 0] -= rest
    farbe[..., 2] -= rest
    a[a < 0.12] = 0
    bild = Image.fromarray(np.dstack([farbe, a * 255]).astype('uint8'), 'RGBA')
    box = bild.getchannel('A').point(lambda x: 255 if x > 40 else 0).getbbox()
    if ziel == 'schlucht':
        box = (556, 38, 556 + 1468, 38 + 795)   # fester Ausschnitt: Staumauer.gd und Hochalm.gd rechnen in diesen Punkten
    bild.crop(box).save('assets/landschaft/%s.png' % ziel)
    print(ziel, bild.size, box)
