"""Bogen SW3 (Kraftwerkshaus links, Staumauer rechts) -> assets/landschaft/kraftwerk_haus.png und staumauer.png

Aufruf (im Projektordner):  python tools/staumauer_schneiden.py
"""
import os

from PIL import Image, ImageChops, ImageDraw, ImageFilter

os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
# frei() und speichern() wie bei den anderen Bildern auf Magenta
quelltext = open('tools/seilbahn_bruecken_schneiden.py', encoding='utf-8').read()
exec(quelltext[quelltext.index('import numpy'):quelltext.index("speichern(frei('bogen_BR1')")].replace("os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))", ''))

s = frei('bogen_SW3')
h = s.width // 2
a = s.getchannel('A').filter(ImageFilter.MinFilter(3))   # 1 Punkt Saum weg
s.putalpha(a)
speichern(s.crop((0, 0, h, s.height)), 'kraftwerk_haus', 700)
speichern(s.crop((h, 0, s.width, s.height)), 'staumauer', 800)

# Bogen SW4 (docs/bergsteiger_kraftwerk_bogen.md): Krafthaus nach Ausbau 1 und 2, im selben Massstab
if any(os.path.exists(f'assets/bogen_roh/bogen_SW4.{e}') for e in ('png', 'jpg', 'jpeg')):
    s = frei('bogen_SW4')
    s.putalpha(s.getchannel('A').filter(ImageFilter.MinFilter(3)))
    eins, zwei = (b.crop(b.getbbox()) for b in (s.crop((0, 0, s.width // 2, s.height)), s.crop((s.width // 2, 0, s.width, s.height))))
    speichern(eins, 'kraftwerk_haus_1', 740)
    speichern(zwei, 'kraftwerk_haus_2', round(740 * zwei.width / eins.width))

# Die Haengebruecke als eigenes Stueck aus schlucht.png: Sie liegt vor der Mauer. Punkte im Bild (Gitter mit halben Werten ab 550/80)
def p(*werte):
    return [(550 + x / 2.0, 80 + y / 2.0) for x, y in werte]

bild = Image.open('assets/landschaft/schlucht.png').convert('RGBA')
maske = Image.new('L', bild.size, 0)
d = ImageDraw.Draw(maske)
d.polygon(p((5, 412), (95, 402), (300, 530), (520, 598), (640, 622), (722, 636), (650, 697), (520, 670), (300, 590), (40, 462), (5, 440)), fill=255)
for linie, dick in [(p((20, 335), (22, 430)), 12), (p((100, 310), (101, 405)), 12), (p((640, 582), (640, 696)), 13), (p((722, 545), (718, 640)), 13),
        (p((100, 320), (170, 400), (300, 478), (430, 538), (545, 566), (640, 568), (722, 556)), 4), (p((22, 345), (100, 425), (220, 500), (380, 565), (520, 598), (640, 598)), 4),
        (p((722, 565), (808, 655)), 4), (p((645, 600), (735, 712)), 4), (p((20, 345), (100, 318)), 3), (p((808, 648), (808, 670)), 9), (p((735, 705), (735, 730)), 9)]:
    d.line(linie, fill=255, width=int(dick / 2) + 1, joint='curve')
for x in [60, 135, 175, 215, 258, 298, 325, 372, 428, 482, 515, 543, 578, 602, 660]:   # Streben des Gelaenders
    oben = 330 + (x - 60) * 0.55 if x < 430 else 545 + (x - 430) * 0.08
    d.line(p((x, oben), (x, oben + 78)), fill=255, width=2)
bild.putalpha(ImageChops.multiply(bild.getchannel('A'), maske))
bild.save('assets/landschaft/schlucht_bruecke.png')
print('schlucht_bruecke', bild.size)
