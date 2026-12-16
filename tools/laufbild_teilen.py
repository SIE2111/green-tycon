"""Schneidet das Laufbild (4x Max nebeneinander auf Weiss) in assets/max_lauf_1..4.png.

Aufruf: python tools/laufbild_teilen.py [Bild] [Name]
Ohne Angaben: der Student. Unternehmer: assets/bogen_roh/max_unternehmer_lauf.jpeg max_unternehmer_lauf
Duenne Bodenlinien werden entfernt.
Alle vier Bilder bekommen die gleiche Groesse, Fuesse unten, Kopf in der Mitte.
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
QUELLE = sys.argv[1] if len(sys.argv) > 1 else "assets/max_lauf_roh/lauf.jpeg"
NAME = sys.argv[2] if len(sys.argv) > 2 else "max_lauf"
bild = np.array(Image.open(ROOT / QUELLE).convert("RGB"))


def ohne_bodenlinie(b, dicke=9):
    """Macht duenne waagrechte Linien im unteren Teil weiss (Schuhe sind dicker)."""
    dunkel = b.min(axis=2) <= 236
    zeilen = np.flatnonzero(dunkel.mean(axis=1) > 0.35)
    for y in zeilen[zeilen > b.shape[0] // 2]:
        for x in np.flatnonzero(dunkel[y]):
            oben, unten = y, y
            while oben > 0 and dunkel[oben - 1, x] and y - oben <= dicke:
                oben -= 1
            while unten < b.shape[0] - 1 and dunkel[unten + 1, x] and unten - y <= dicke:
                unten += 1
            if unten - oben < dicke:
                b[oben:unten + 1, x] = 255
                dunkel[oben:unten + 1, x] = False


ohne_bodenlinie(bild)



def inseln(maske):
    """Nummeriert zusammenhaengende Flaechen (Zeilenstuecke verbinden)."""
    eltern = [0]

    def wurzel(i):
        while eltern[i] != i:
            eltern[i] = eltern[eltern[i]]
            i = eltern[i]
        return i

    stuecke, oben = [], []
    for y, zeile in enumerate(maske):
        kanten = np.flatnonzero(np.diff(np.concatenate(([0], zeile.view(np.int8), [0]))))
        hier = []
        for x0, x1 in zip(kanten[::2], kanten[1::2]):
            nr = 0
            for a0, a1, m in oben:
                if a0 < x1 and x0 < a1:
                    if nr == 0:
                        nr = wurzel(m)
                    else:
                        eltern[wurzel(m)] = nr
            if nr == 0:
                nr = len(eltern)
                eltern.append(nr)
            hier.append((x0, x1, nr))
        stuecke += [(y, x0, x1, nr) for x0, x1, nr in hier]
        oben = hier
    marken = np.zeros(maske.shape, np.int32)
    for y, x0, x1, nr in stuecke:
        marken[y, x0:x1] = wurzel(nr)
    return marken


# Hintergrund: helle Flaechen, die den Rand beruehren, plus grosse reinweisse Loecher (Arm/Koerper)
marken = inseln(bild.min(axis=2) > 236)
rand = np.unique(np.concatenate([marken[0], marken[-1], marken[:, 0], marken[:, -1]]))
hg = np.isin(marken, rand[rand > 0])
for i, groesse in zip(*np.unique(marken[(marken > 0) & ~hg], return_counts=True)):
    if groesse > 150 and bild[marken == i].mean() > 251:
        hg |= marken == i

teile = inseln(~hg)
nummern, groessen = np.unique(teile[teile > 0], return_counts=True)
vier = sorted(nummern[np.argsort(groessen)[-4:]], key=lambda i: np.nonzero(teile == i)[1].mean())

ausschnitte = []
for i in vier:
    maske = teile == i
    ys, xs = np.nonzero(maske)
    y0, y1, x0, x1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
    alpha = Image.fromarray((maske[y0:y1, x0:x1] * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(0.7))
    figur = Image.fromarray(bild[y0:y1, x0:x1]).convert("RGBA")
    figur.putalpha(alpha)
    kopf = maske[y0:y0 + (y1 - y0) // 5, x0:x1]
    mitte = float(np.nonzero(kopf)[1].mean())
    ausschnitte.append((figur, mitte))

halb = max(max(m, f.width - m) for f, m in ausschnitte)
breite, hoehe = int(halb * 2) + 4, max(f.height for f, _ in ausschnitte)
for nr, (figur, mitte) in enumerate(ausschnitte, 1):
    flaeche = Image.new("RGBA", (breite, hoehe), (0, 0, 0, 0))
    flaeche.paste(figur, (int(breite / 2 - mitte), hoehe - figur.height))
    klein = flaeche.resize((round(breite * 700 / hoehe), 700), Image.LANCZOS)
    klein.save(ROOT / f"assets/{NAME}_{nr}.png")
    print(nr, klein.size)
