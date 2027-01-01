# Felswand um den Stausee und Berggelaende dahinter (Wunsch des Nutzers 1.1.2027): vorher sah man dort flache Wiese.
# Gipfel und Almboden aus gebirge.png, Fels und Tannen aus hochalm.png. Schreibt stausee_hinten.png in den Punkten von
# schlucht.png: linke obere Ecke bei ECKE (Hochalm.HINTEN_ECKE). Nach neuen Bergbildern neu laufen lassen.
import os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
ECKE = (200, -820)
B, H = 1400, 1000
g = Image.open('assets/landschaft/gebirge.png').convert('RGBA')
h = Image.open('assets/landschaft/hochalm.png').convert('RGBA')
bild = Image.new('RGBA', (B, H), (0, 0, 0, 0))


def ort(x, y):
    return (int(x - ECKE[0]), int(y - ECKE[1]))


def weich(im, unten=0, seite=0):
    """Rand unten und seitlich weich auslaufen lassen"""
    a = np.asarray(im).astype(float)
    hh, bb = a.shape[:2]
    if unten:
        a[..., 3] *= np.clip((hh - np.arange(hh)) / float(unten), 0, 1)[:, None]
    if seite:
        x = np.arange(bb)
        a[..., 3] *= np.clip(np.minimum(x, bb - 1 - x) / float(seite), 0, 1)[None, :]
    return Image.fromarray(a.astype('uint8'), 'RGBA')


def stueck(quelle, kasten, mass, x, y, spiegeln=False, unten=0, seite=0):
    n = quelle.crop(kasten)
    n = n.resize((int(n.width * mass), int(n.height * mass)), Image.LANCZOS)
    if spiegeln:
        n = n.transpose(Image.FLIP_LEFT_RIGHT)
    n = weich(n, unten, seite)
    bild.alpha_composite(n, ort(x - n.width / 2, y))


# Almboden: Wiese ohne Felder aus dem Bild des grossen Bergs, mehrmals weich uebereinander
WIESE = (640, 880, 1420, 1190)
for x, y, m, sp in [(850, -420, 1.15, False), (640, -300, 0.95, True), (1150, -320, 1.0, False), (900, -230, 1.2, True), (700, -140, 0.9, False), (1130, -150, 0.95, True)]:
    stueck(g, WIESE, m, x, y, sp, 70, 130)
# Gipfel hinten
stueck(g, (500, 0, 1840, 700), 0.74, 900, -800, False, 150, 60)
stueck(g, (470, 340, 980, 720), 0.8, 500, -480, False, 110, 60)    # linke Felskuppe
stueck(g, (1280, 260, 1830, 660), 0.8, 1330, -480, False, 110, 60)  # rechte Felskuppe


# Felsbaender unverzerrt aus dem Bild des grossen Bergs: [Ausschnitt, Umriss darin]
FELS = {
    'a': ((270, 640, 810, 940), [(95, 70), (180, 25), (330, 30), (420, 80), (522, 110), (540, 185), (430, 250), (385, 288), (200, 300), (40, 300), (50, 180)]),
    'b': ((1440, 640, 1900, 900), [(10, 90), (60, 30), (250, 8), (420, 40), (458, 120), (460, 230), (330, 248), (120, 250), (20, 215), (0, 140)]),
    'c': ((940, 660, 1460, 900), [(0, 40), (90, 8), (300, 22), (450, 18), (520, 22), (520, 85), (430, 165), (365, 232), (280, 218), (150, 172), (40, 122), (0, 82)]),
}


def fels(art, x, unten, mass, spiegeln=False):
    kasten, umriss = FELS[art]
    n = g.crop(kasten)
    m = Image.new('L', n.size, 0)
    ImageDraw.Draw(m).polygon(umriss, fill=255)
    m = m.filter(ImageFilter.GaussianBlur(2.0))
    n.putalpha(Image.fromarray(np.minimum(np.asarray(m), np.asarray(n.getchannel('A')))))
    n = n.resize((int(n.width * mass), int(n.height * mass)), Image.LANCZOS)
    if spiegeln:
        n = n.transpose(Image.FLIP_LEFT_RIGHT)
    n = weich(n, 28, 30)   # keine geraden Schnittkanten am Fuss und an den Seiten (1.1.2027)
    bild.alpha_composite(n, ort(x - n.width / 2, unten - n.height))


# hintere, hoehere Stufe, dann die Wand direkt hinter dem See (ihr Fuss liegt unter dem Wasser)
for art, x, unten, m, sp in [('b', 520, -80, 0.75, True), ('a', 1330, -110, 0.7, False), ('c', 1080, -120, 0.75, True), ('b', 760, -110, 0.68, False),
        ('a', 585, 190, 0.85, False), ('b', 1390, 70, 0.85, True), ('c', 850, 55, 0.9, False), ('b', 1150, 45, 0.9, False), ('a', 990, 40, 0.6, True)]:
    fels(art, x, unten, m, sp)

# Tannen auf den Stufen und an den Seiten
t = np.asarray(h.crop((2183, 832, 2272, 1048))).astype(float)
t[..., 3] *= np.clip((150 - t[..., :3].mean(axis=2)) / 20.0, 0, 1)
yy, xx = np.mgrid[0:t.shape[0], 0:t.shape[1]]
halb = np.where(yy < 182, 4 + yy / 182 * 42, 11)
t[..., 3] *= np.clip((halb - abs(xx - 48)) / 2.0, 0, 1) * np.clip((212 - yy) / 6.0, 0, 1)
tanne = Image.fromarray(t.astype('uint8'), 'RGBA')
rng = np.random.default_rng(8)
baeume = [(x + rng.uniform(-18, 18), y + rng.uniform(-14, 14), m) for x, y, m in [
    (480, -250, 0.7), (530, -235, 0.55), (600, -205, 0.6), (720, -200, 0.5), (760, -215, 0.62), (1120, -215, 0.55), (1170, -222, 0.68),
    (1220, -232, 0.5), (1380, -265, 0.7), (1440, -260, 0.55), (470, -105, 0.75), (520, -90, 0.6), (900, -135, 0.45), (940, -128, 0.55),
    (470, 205, 0.6), (505, 196, 0.45), (545, 212, 0.65), (590, 200, 0.5), (415, 226, 0.7), (450, 232, 0.55), (490, 234, 0.5), (1300, -150, 0.6), (1360, -158, 0.75), (1420, -140, 0.55), (660, -380, 0.4), (700, -385, 0.5), (1080, -400, 0.45), (1120, -390, 0.38)]]
for x, y, m in sorted(baeume, key=lambda b: b[1]):
    n = tanne.resize((int(89 * m), int(216 * m)), Image.LANCZOS)
    if rng.random() < 0.5:
        n = n.transpose(Image.FLIP_LEFT_RIGHT)
    bild.alpha_composite(n, ort(x - n.width / 2, y - n.height))
bild.save('assets/landschaft/stausee_hinten.png')
print(bild.size)
