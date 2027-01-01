"""Wo in den gemalten Bildern der Schlucht Wasser ist und wohin es fliesst: assets/landschaft/<name>_fluss.png
Rot/Gruen = Richtung (0.5 = steht), Blau = Tempo, Deckkraft = Wasser. Nach einem neuen Bild die Flaechen neu ablesen.

Aufruf (im Projektordner):  python tools/wasser_masken.py
"""
import os

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))


def g(*w):   # Punkte der Schlucht: Gitter mit halben Werten ab 550/80
    return [(550 + x / 2.0, 80 + y / 2.0) for x, y in w]


# [Flaeche, Richtung (x, y), Tempo 0..1]
BILDER = {
    'schlucht': [
        [g((900, 150), (1000, 70), (1100, 40), (1240, 85), (1130, 135), (1010, 175), (930, 195)), (-0.8, 0.5), 0.4],
        [g((835, 185), (905, 160), (1005, 185), (978, 445), (815, 445)), (-0.15, 1.0), 1.0],
        [g((690, 420), (940, 420), (940, 500), (870, 585), (700, 650), (540, 610), (600, 530)), (-0.85, 0.4), 0.45],
        [g((560, 650), (450, 700), (300, 790), (110, 915), (-60, 945), (-40, 1000), (180, 1000), (330, 985), (430, 870), (580, 745)), (-0.8, 0.55), 0.5],
        [g((30, 975), (120, 965), (240, 1030), (215, 1135), (30, 1095)), (-0.3, 1.0), 0.9],
        [g((-80, 1070), (40, 1085), (235, 1135), (285, 1165), (140, 1235), (-80, 1235)), (-0.85, 0.5), 0.35],
        [[(477, 700), (503, 707), (530, 723), (550, 740), (570, 747), (593, 754), (613, 757), (613, 767), (543, 767), (510, 747), (477, 733)], (-0.5, 0.85), 0.45],   # vor der Wehrkrone
    ],
    'staumauer': [
        [[(340, 445), (378, 455), (350, 530), (300, 545), (292, 515)], (-0.45, 0.9), 1.0],
        [[(215, 525), (300, 505), (400, 530), (390, 575), (300, 590), (225, 560)], (-0.7, 0.35), 0.3],
    ],
    'kraftwerk_haus': [
        [[(428, 478), (475, 470), (515, 510), (575, 545), (548, 578), (480, 560), (430, 520)], (0.75, 0.6), 0.7],
    ],
}

for name, flaechen in BILDER.items():
    bild = np.asarray(Image.open('assets/landschaft/%s.png' % name).convert('RGBA')).astype(int)
    r, gr, b, a = (bild[..., i] for i in range(4))
    wasser = (a > 200) & (((b - r > 10) & (b >= gr - 6)) | ((np.minimum(np.minimum(r, gr), b) > 195) & (b >= r)))
    h, w = a.shape
    aus = np.zeros((h, w, 4), np.uint8)
    aus[..., 0] = aus[..., 1] = 128
    for punkte, (dx, dy), tempo in flaechen:
        m = Image.new('L', (w, h), 0)
        ImageDraw.Draw(m).polygon(punkte, fill=255)
        drin = (np.asarray(m) > 0) & wasser
        l = (dx * dx + dy * dy) ** 0.5
        aus[drin] = (int(128 + 127 * dx / l), int(128 + 127 * dy / l), int(255 * tempo), 255)
    alpha = Image.fromarray(aus[..., 3]).filter(ImageFilter.MaxFilter(3)).filter(ImageFilter.GaussianBlur(1.5))
    aus[..., 3] = np.asarray(alpha)
    Image.fromarray(aus, 'RGBA').save('assets/landschaft/%s_fluss.png' % name)
    print(name, int((aus[..., 3] > 128).sum()))
