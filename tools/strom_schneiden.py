"""Bogen ST1 (Strommast, Holzmast, Umspannstation) -> assets/landschaft/strommast.png, holzmast.png, umspannstation.png
Die Punkte in scripts/Stromleitung.gd sind Punkte im Bogen (2000 breit) minus die linke obere Ecke hier.

Aufruf (im Projektordner):  python tools/strom_schneiden.py
"""
import os

from PIL import Image, ImageFilter

os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
quelltext = open('tools/seilbahn_bruecken_schneiden.py', encoding='utf-8').read()
exec(quelltext[quelltext.index('import numpy'):quelltext.index("speichern(frei('bogen_BR1')")].replace("os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))", ''))

s = frei('bogen_ST1')
s = s.resize((2000, round(s.height * 2000 / s.width)), Image.LANCZOS)
for ziel, kasten in [('strommast', (190, 130, 590, 1010)), ('holzmast', (860, 210, 1140, 960)), ('umspannstation', (1240, 410, 1930, 915))]:
    b = s.crop(kasten)
    if ziel == 'strommast':   # feines Gitter kraeftiger, sonst ist es klein kaum zu sehen
        dicht = b.getchannel('A').filter(ImageFilter.MaxFilter(3))
        grund = Image.new('RGBA', b.size, (70, 74, 82, 0))
        grund.putalpha(dicht)
        b = Image.alpha_composite(grund, b)
    b.save('assets/landschaft/%s.png' % ziel)
    print(ziel, kasten)

# Schalthaus der Umspannstation: das Krafthaus ohne Rohr und Wasser (Mauer daneben schraeg darueber kopiert)
import numpy as np
from PIL import ImageDraw, ImageFilter

haus = Image.open('assets/landschaft/kraftwerk_haus.png').convert('RGBA')
nach = haus.copy()
ersatz = Image.new('RGBA', haus.size)
ersatz.paste(haus, (100, -50))   # Quelle liegt links unten: so laeuft die Mauer
m = Image.new('L', haus.size, 0)
ImageDraw.Draw(m).polygon([(418, 470), (470, 445), (505, 470), (520, 505), (610, 535), (600, 600), (470, 600), (418, 540)], fill=255)
nach.paste(ersatz, (0, 0), m.filter(ImageFilter.GaussianBlur(3)))
behalten = Image.new('L', haus.size, 0)
ImageDraw.Draw(behalten).polygon([(0, 0), (700, 0), (700, 190), (598, 195), (571, 240), (572, 420), (520, 470), (430, 530), (360, 600), (0, 600)], fill=255)
a = np.asarray(nach).copy()
a[..., 3] = np.minimum(a[..., 3], np.asarray(behalten.filter(ImageFilter.GaussianBlur(1))))
b = Image.fromarray(a, 'RGBA')
b.crop(b.getbbox()).save('assets/landschaft/umspann_haus.png')
print('umspann_haus', b.getbbox())

