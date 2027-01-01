"""Verkehrstafeln (Wunsch des Nutzers 1.1.2027) wie in Oesterreich: malt assets/schilder/<name>.png, gesetzt von scripts/Wegrand.gd
Aufruf im Projektordner: python tools/schilder.py   danach im Spiel importieren (Mipmaps an)
"""
import math
import os

from PIL import Image, ImageDraw, ImageFont

os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
os.makedirs('assets/schilder', exist_ok=True)
G, F = 160, 4                      # Bildgroesse, so viel groesser wird gemalt
ROT, BLAU, WEISS, SCHWARZ, GRAU, RAND = '#c81e1e', '#1f5fae', '#fbfbf6', '#1c1c1e', '#9aa0a6', '#33353a'


def neu():
    b = Image.new('RGBA', (G * F, G * F), (0, 0, 0, 0))
    return b, ImageDraw.Draw(b)


def k(*p):
    return [(x * F, y * F) for x, y in p]


def strich(d, punkte, breit, farbe):
    d.line(k(*punkte), fill=farbe, width=int(breit * F), joint='curve')
    for x, y in (punkte[0], punkte[-1]):
        kreis(d, x, y, breit / 2, farbe)


def kreis(d, x, y, r, farbe=None, rand=None, breit=0):
    d.ellipse([(x - r) * F, (y - r) * F, (x + r) * F, (y + r) * F], fill=farbe, outline=rand, width=int(breit * F))


def dreieck(d, r, farbe, unten=False, my=92):
    """gleichseitig mit runden Ecken; r = Abstand der Ecken zur Mitte"""
    s = -1 if unten else 1
    p = [(80 + (r - 8) * math.sin(w), my - s * (r - 8) * math.cos(w)) for w in (0, 2 * math.pi / 3, 4 * math.pi / 3)]
    d.polygon(k(*p), fill=farbe)
    for i in range(3):
        strich(d, [p[i], p[(i + 1) % 3]], 16, farbe)


def warnung():
    b, d = neu()
    dreieck(d, 84, RAND)
    dreieck(d, 81, ROT)
    dreieck(d, 52, WEISS)
    return b, d


def rund():
    b, d = neu()
    kreis(d, 80, 80, 76, RAND)
    kreis(d, 80, 80, 73, WEISS)
    kreis(d, 80, 80, 67, BLAU)
    return b, d


def mensch(d, x, y, h, farbe, lauf=1):
    """Fuss bei (x, y), h = Hoehe"""
    e = h / 100
    kreis(d, x, y - 90 * e, 11 * e, farbe)
    strich(d, [(x, y - 72 * e), (x - 2 * e * lauf, y - 42 * e)], 17 * e, farbe)
    strich(d, [(x - 2 * e * lauf, y - 42 * e), (x + 11 * e * lauf, y - 22 * e), (x + 13 * e * lauf, y)], 9 * e, farbe)
    strich(d, [(x - 2 * e * lauf, y - 42 * e), (x - 8 * e * lauf, y - 20 * e), (x - 21 * e * lauf, y - 3 * e)], 9 * e, farbe)
    strich(d, [(x, y - 72 * e), (x + 15 * e * lauf, y - 55 * e), (x + 24 * e * lauf, y - 48 * e)], 7 * e, farbe)
    strich(d, [(x, y - 72 * e), (x - 15 * e * lauf, y - 55 * e), (x - 19 * e * lauf, y - 42 * e)], 7 * e, farbe)


def fertig(b, name):
    b.resize((G, G), Image.LANCZOS).save(f'assets/schilder/{name}.png')


b, d = rund()                      # Gehweg
mensch(d, 66, 130, 96, WEISS)
mensch(d, 103, 130, 62, WEISS)
strich(d, [(86, 84), (95, 92)], 6, WEISS)
fertig(b, 'gehweg')

b, d = rund()                      # Radweg
for x in (48, 112):
    kreis(d, x, 96, 22, None, WEISS, 6)
strich(d, [(48, 96), (64, 66), (98, 66), (112, 96)], 6, WEISS)
strich(d, [(64, 66), (78, 96), (98, 66)], 6, WEISS)
strich(d, [(48, 96), (78, 96)], 6, WEISS)
strich(d, [(64, 66), (60, 56)], 6, WEISS)
strich(d, [(52, 55), (69, 55)], 7, WEISS)
strich(d, [(98, 66), (94, 50), (107, 47)], 6, WEISS)
fertig(b, 'radweg')

b, d = neu()                       # Vorrang geben
dreieck(d, 84, RAND, True, 62)
dreieck(d, 81, ROT, True, 62)
dreieck(d, 50, WEISS, True, 62)
fertig(b, 'vorrang')

for name, s in [('kurve_rechts', 1), ('kurve_links', -1)]:
    b, d = warnung()
    strich(d, [(80 - 12 * s, 116), (80 - 12 * s, 92), (80 - 8 * s, 84), (80 + 2 * s, 80), (80 + 8 * s, 80)], 11, SCHWARZ)
    d.polygon(k((80 + 7 * s, 67), (80 + 7 * s, 93), (80 + 26 * s, 80)), fill=SCHWARZ)
    fertig(b, name)

b, d = warnung()                   # Bahnuebergang mit Schranken: Zaun
for x in (58, 73, 88, 103):
    d.polygon(k((x - 5, 117), (x - 5, 84), (x, 76), (x + 5, 84), (x + 5, 117)), fill=SCHWARZ)
for y in (91, 106):
    strich(d, [(51, y), (110, y)], 6, SCHWARZ)
fertig(b, 'bahn_schranke')

b, d = warnung()                   # ohne Schranken: Dampflok
d.rounded_rectangle([v * F for v in (56, 84, 92, 104)], 5 * F, fill=SCHWARZ)
d.rectangle([v * F for v in (86, 72, 108, 104)], fill=SCHWARZ)
d.rectangle([v * F for v in (92, 77, 102, 86)], fill=WEISS)
d.rectangle([v * F for v in (61, 73, 69, 88)], fill=SCHWARZ)
for x in (62, 79, 98):
    kreis(d, x, 108, 8, SCHWARZ)
    kreis(d, x, 108, 3, WEISS)
fertig(b, 'bahn')

b, d = warnung()                   # Kinder
mensch(d, 67, 118, 54, SCHWARZ)
mensch(d, 96, 118, 44, SCHWARZ)
fertig(b, 'kinder')

for name, zahl in [('tempo30', '30'), ('tempo50', '50'), ('tempo100', '100'), ('tempo130', '130')]:
    b, d = neu()
    kreis(d, 80, 80, 76, RAND)
    kreis(d, 80, 80, 74, ROT)
    kreis(d, 80, 80, 56, WEISS)
    f = ImageFont.truetype('arialbd.ttf', (72 if len(zahl) == 2 else 52) * F)
    d.text((80 * F, 79 * F), zahl, fill=SCHWARZ, font=f, anchor='mm')
    fertig(b, name)

b, d = neu()                       # Einfahrt verboten
kreis(d, 80, 80, 76, RAND)
kreis(d, 80, 80, 73, WEISS)
kreis(d, 80, 80, 68, ROT)
d.rounded_rectangle([v * F for v in (32, 67, 128, 93)], 4 * F, fill=WEISS)
fertig(b, 'einfahrt_verboten')


def eckig(oben=8, unten=152):
    b, d = neu()
    d.rounded_rectangle([v * F for v in (6, oben - 2, 154, unten + 2)], 12 * F, fill=RAND)
    d.rounded_rectangle([v * F for v in (9, oben + 1, 151, unten - 1)], 10 * F, fill=WEISS)
    d.rounded_rectangle([v * F for v in (14, oben + 6, 146, unten - 6)], 7 * F, fill=BLAU)
    return b, d


b, d = eckig(42, 118)              # Einbahnstrasse
d.polygon(k((28, 70), (92, 70), (92, 54), (134, 80), (92, 106), (92, 90), (28, 90)), fill=WEISS)
fertig(b, 'einbahn')

b, d = eckig()                     # Schutzweg
d.polygon(k((80, 20), (140, 138), (20, 138)), fill=WEISS)
for x in (40, 62, 84, 106):
    d.polygon(k((x + 3, 122), (x + 13, 122), (x + 15, 134), (x, 134)), fill=SCHWARZ)
mensch(d, 80, 120, 74, SCHWARZ)
fertig(b, 'schutzweg')

b, d = eckig()                     # Parken
d.text((80 * F, 80 * F), 'P', fill=WEISS, font=ImageFont.truetype('arialbd.ttf', 122 * F), anchor='mm')
fertig(b, 'parken')

b, d = neu()                       # Rueckseiten rund und eckig
kreis(d, 80, 80, 76, RAND)
kreis(d, 80, 80, 73, GRAU)
for y in (62, 98):
    strich(d, [(50, y), (110, y)], 6, '#6f757c')
fertig(b, 'hinten_rund')
b, d = neu()
d.rounded_rectangle([v * F for v in (6, 40, 154, 120)], 12 * F, fill=RAND)
d.rounded_rectangle([v * F for v in (9, 43, 151, 117)], 10 * F, fill=GRAU)
for y in (62, 98):
    strich(d, [(50, y), (110, y)], 6, '#6f757c')
fertig(b, 'hinten_eck')

for name in ('hinten_drei', 'hinten_vorrang'):   # Rueckseiten
    b, d = neu()
    u = name == 'hinten_vorrang'
    dreieck(d, 84, RAND, u, 62 if u else 92)
    dreieck(d, 80, GRAU, u, 62 if u else 92)
    for y in (62, 92) if u else (82, 112):
        strich(d, [(62, y), (98, y)], 6, '#6f757c')
    fertig(b, name)
