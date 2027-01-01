"""Schoene Laterne fuer den Fussweg aus Asphalt (Wunsch des Nutzers 1.1.2027): schneidet sie ohne Rasenfleck aus
assets/landschaft/laterne.png und malt einen weichen Lichtschein. Nach einem neuen Laternen-Bild die Punkte neu ablesen.
Aufruf im Projektordner: python tools/weglampe.py   danach im Spiel importieren (Mipmaps an)
"""
import os

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
b = Image.open('assets/landschaft/laterne.png').convert('RGBA')
UMRISS = [(187, 0), (197, 0), (199, 16), (227, 38), (225, 46), (211, 100), (203, 104), (232, 92), (236, 104), (222, 118), (214, 132), (202, 136), (201, 205), (207, 214), (207, 228), (212, 272),
          (219, 284), (216, 296), (192, 300), (168, 296), (165, 284), (172, 272), (177, 228), (177, 214), (184, 205), (184, 148), (176, 136), (166, 140), (150, 132), (150, 122), (182, 110), (182, 102), (171, 96), (157, 46), (155, 38), (185, 16)]
m = Image.new('L', (b.width * 4, b.height * 4), 0)
ImageDraw.Draw(m).polygon([(x * 4, y * 4) for x, y in UMRISS], fill=255)
m = np.asarray(m.resize(b.size, Image.LANCZOS)).astype(float) / 255
p = np.asarray(b).astype(float)
y, x = np.mgrid[0:b.height, 0:b.width]
r, g, bl = p[..., 0], p[..., 1], p[..., 2]
rasen = (g > r + 4) & (g > bl + 12) & (y > 104)
neben = (y > 47) & (y < 100) & (abs(x - 191.5) > 31 - (y - 47) * 0.2)   # Papierrand neben dem Glas
glas = (y > 38) & (y < 104) & (abs(x - 191) < 36 - (y - 38) * 0.22)
hell = (p[..., :3].min(axis=2) > 165) & ~glas
weg = Image.fromarray(((rasen | hell | neben) * 255).astype('uint8')).filter(ImageFilter.MaxFilter(3)).filter(ImageFilter.GaussianBlur(0.7))
p[..., 3] *= m * (1 - np.asarray(weg).astype(float) / 255)
lampe = Image.fromarray(p.astype('uint8'), 'RGBA').crop((112, 0, 272, 300))
d = np.hypot((np.mgrid[0:300, 0:160][1] - 79) / 74.0, (np.mgrid[0:300, 0:160][0] - 70) / 70.0)
schein = np.zeros((300, 160, 4))
schein[..., :3] = (255, 222, 140)
schein[..., 3] = 120 * np.clip(1 - d, 0, 1) ** 1.6
e = Image.fromarray(schein.astype('uint8'), 'RGBA')
e.alpha_composite(lampe)
e.save('assets/landschaft/weglampe.png')
print('weglampe', e.size, 'Fuss bei', (80, 293))
