"""Schneidet das Laufbild (4x Max nebeneinander auf Weiss) in assets/max_lauf_1..4.png.

Aufruf: python tools/laufbild_teilen.py
Alle vier Bilder bekommen die gleiche Groesse, Fuesse unten, Kopf in der Mitte.
"""
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
bild = np.array(Image.open(ROOT / "assets/max_lauf_roh/lauf.jpeg").convert("RGB"))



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
    if groesse > 600 and bild[marken == i].mean() > 250:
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
    klein.save(ROOT / f"assets/max_lauf_{nr}.png")
    print(nr, klein.size)
