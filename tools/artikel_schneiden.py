"""Artikel-Bilder und die vier Gesichter von K.I. zuschneiden und freistellen.

assets/bogen_roh/bogen_A<nr>.*    ->  assets/items/<id>.png       (Plan: tools/artikelbogen.py)
assets/bogen_roh/ki_roboter.*     ->  assets/ki_roboter*.png      (Reihenfolge: docs/ki_roboter.md)

Aufruf (im Projektordner):  python tools/artikel_schneiden.py        alles, was noch fehlt
                            python tools/artikel_schneiden.py A1 ki  nur diese, vorhandene ersetzen
"""
import sys
import tempfile
from pathlib import Path

import numpy as np
from PIL import Image

import bogen_schneiden
import gebaeude_freistellen as frei
from artikelbogen import BOGEN

ROOT = Path(__file__).resolve().parent.parent
QUELLE = ROOT / "assets" / "bogen_roh"
KI = ["ki_roboter", "ki_roboter_neu", "ki_roboter_denkt", "ki_roboter_freut"]
GROESSE = 256
frei.MAX_BREITE = 10 ** 6   # erst hier verkleinern, sonst bekommen breite Bilder einen anderen Massstab
# weisse Luecken (z. B. unter Tischen) ab dieser Pixelzahl entfernen, siehe gebaeude_freistellen.py
frei.MIN_LOCH_JE_BILD.update({"windkanal_1": 400, "pruefstand_1": 150, "messgeraet_1": 150, "mikroskop_1": 400, "reinraum_1": frei.NIE})


def teile(pfad, spalten, reihen, ids):
    """Schneidet den Bogen und stellt jedes Teil frei: {id: RGBA-Bild}"""
    with tempfile.TemporaryDirectory() as t:
        bogen_schneiden.ZIEL = Path(t)
        bogen_schneiden.schneide(pfad, spalten, reihen, ids)
        return {i: frei.freistellen(Path(t) / f"{i}_1.jpg") for i in ids}


def finde(name):
    return next((p for p in sorted(QUELLE.glob(name + ".*")) if p.suffix.lower() in (".png", ".jpg", ".jpeg", ".webp")), None)


def kopf_mitte(bild):
    """Waagrechte Mitte des Kopfes = Mitte zwischen den orangen Ohren."""
    a = np.asarray(bild).astype(int)
    h = a.shape[0]
    orange = (a[:, :, 3] > 200) & (a[:, :, 0] > 170) & (a[:, :, 0] - a[:, :, 2] > 90) & (a[:, :, 0] - a[:, :, 1] > 50)
    xs = np.nonzero(orange[h // 4: int(h * 0.65)].sum(axis=0) > 5)[0]
    return (xs.min() + xs.max()) / 2


if __name__ == "__main__":
    nur = sys.argv[1:]
    for nr, (titel, sp, re_, art) in BOGEN.items():
        pfad, ids = finde(f"bogen_{nr}"), [a[0] for a in art]
        if pfad is None or (nur and nr not in nur) or (not nur and all((ROOT / f"assets/items/{i}.png").exists() for i in ids)):
            continue
        print(f"Bogen {nr}: {titel}")
        for i, b in teile(pfad, sp, re_, ids).items():
            b.thumbnail((GROESSE, GROESSE), Image.LANCZOS)
            b.save(ROOT / f"assets/items/{i}.png")
    pfad = finde("ki_roboter")
    if pfad and ("ki" in nur or (not nur and not (ROOT / "assets/ki_roboter_freut.png").exists())):
        print("K.I.")
        alle = teile(pfad, 2, 2, KI)
        # gleicher Ausschnitt fuer alle, damit der Kopf beim Wechsel des Gesichts nicht springt
        mitten = {i: kopf_mitte(b) for i, b in alle.items()}
        halb = max(max(mitten[i], b.width - mitten[i], b.height / 2) for i, b in alle.items())
        seite = int(np.ceil(halb * 2))
        for i, b in alle.items():
            q = Image.new("RGBA", (seite, seite), (0, 0, 0, 0))
            q.paste(b, (round(seite / 2 - mitten[i]), seite - b.height))
            q.resize((GROESSE, GROESSE), Image.LANCZOS).save(ROOT / f"assets/{i}.png")
