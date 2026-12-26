"""Tiere zuschneiden: assets/bogen_roh/bogen_T1.* und bogen_T2.* -> assets/tiere/<id>_1.png und _2.png
Prompts und Reihenfolge: docs/tiere_bogen.md.  Aufruf (im Projektordner):  python tools/tiere_schneiden.py
"""
import tempfile
from pathlib import Path

import numpy as np
from PIL import Image

import gebaeude_freistellen as frei
from artikel_schneiden import schneide_raster

ROOT = Path(__file__).resolve().parent.parent
BOGEN = {"T1": ["hase", "eichhoernchen", "igel", "reh", "fuchs"], "T2": ["spatz", "schwalbe", "bussard", "storch"]}

# Schnabelspitze im Bogen T2 (Bildpunkte bei 2000 Breite), Fluegel oben und unten: daran wird ausgerichtet
SCHNABEL = {"spatz": [(450, 342), (450, 742)], "schwalbe": [(938, 352), (942, 742)],
            "bussard": [(1400, 392), (1390, 748)], "storch": [(1941, 412), (1942, 774)]}
MASS = 0.45   # Bildpunkte im Ziel je Bildpunkt im Bogen (2000 breit)


def rahmen(bogen, spalte, reihe, spalten):
    """Rand der Zeichnung im Rasterfeld, in Bogenpunkten."""
    h, w = bogen.shape
    x0, y0 = w * spalte // spalten, h * reihe // 2
    ys, xs = np.nonzero(bogen[y0:h * (reihe + 1) // 2, x0:w * (spalte + 1) // spalten] < 200)
    return xs.min() + x0, ys.min() + y0, xs.max() + x0 + 1, ys.max() + y0 + 1


if __name__ == "__main__":
    ziel = ROOT / "assets/tiere"
    ziel.mkdir(exist_ok=True)
    for nr, tiere in BOGEN.items():
        quelle = [p for p in (ROOT / "assets/bogen_roh").glob(f"bogen_{nr}.*") if p.suffix != ".import"]
        if not quelle:
            print(f"bogen_{nr} fehlt noch")
            continue
        grau = Image.open(quelle[0]).convert("L")
        f = 2000 / grau.width
        grau = np.asarray(grau)
        ids = [f"{t}_{n}" for n in (1, 2) for t in tiere]
        for i in ids:
            frei.MIN_LOCH_JE_BILD[i + "_1"] = 150 if nr == "T1" else frei.NIE   # Voegel haben keine Loecher
        with tempfile.TemporaryDirectory() as t:
            schneide_raster(quelle[0], len(tiere), 2, ids, Path(t))
            for s, tier in enumerate(tiere):
                teile = []
                for n in (0, 1):
                    bild = frei.freistellen(Path(t) / f"{tier}_{n + 1}_1.jpg")
                    bild = bild.crop(bild.getbbox())
                    x0, y0, x1, y1 = [v * f for v in rahmen(grau, s, n, len(tiere))]
                    bild = bild.resize((round((x1 - x0) * MASS), round((y1 - y0) * MASS)), Image.Resampling.LANCZOS)
                    teile.append((bild, x0, y0))
                if tier in SCHNABEL:   # gemeinsame Flaeche, der Kopf bleibt beim Fluegelschlag an derselben Stelle
                    orte = [((x0 - sx) * MASS, (y0 - sy) * MASS) for (b, x0, y0), (sx, sy) in zip(teile, SCHNABEL[tier])]
                    lx, ly = min(o[0] for o in orte), min(o[1] for o in orte)
                    b = round(max(o[0] + d[0].width for o, d in zip(orte, teile)) - lx) + 1
                    h = round(max(o[1] + d[0].height for o, d in zip(orte, teile)) - ly) + 1
                    neu = []
                    for (ox, oy), d in zip(orte, teile):
                        flaeche = Image.new("RGBA", (b, h))
                        flaeche.paste(d[0], (round(ox - lx), round(oy - ly)))
                        neu.append(flaeche)
                else:
                    neu = [d[0] for d in teile]
                for n in (0, 1):
                    neu[n].save(ziel / f"{tier}_{n + 1}.png")
                    print(tier, n + 1, neu[n].size)
