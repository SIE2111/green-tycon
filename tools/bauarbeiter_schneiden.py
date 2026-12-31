"""Bauarbeiter zuschneiden: assets/bogen_roh/bogen_BA1.* -> assets/verkehr/bau_<art>_1.png und _2.png

Prompt und Reihenfolge: docs/bauarbeiter_bogen.md. Alle behalten denselben Massstab (wer aufrecht steht, ist 200 Punkte
hoch), die Fuesse stehen unten in der Mitte. Danach im Spiel importieren (Mipmaps an).

Aufruf (im Projektordner):  python tools/bauarbeiter_schneiden.py
"""
import sys
import tempfile
from pathlib import Path

from PIL import Image

import gebaeude_freistellen as frei
from artikel_schneiden import schneide_raster
from holzfaeller_schneiden import fuesse_mitte

ROOT = Path(__file__).resolve().parent.parent
ZIEL = ROOT / "assets" / "verkehr"
ARTEN = ["schaufel", "hammer", "tragen", "bohrer", "plan"]   # wie in scripts/Bauarbeiter.gd
IDS = [f"bau_{a}_{i}" for i in (1, 2) for a in ARTEN]
HOCH = 200


def schneiden(quelle, ziel):
    frei.MAX_BREITE = 10 ** 6   # erst hier verkleinern, sonst hat jede Pose einen anderen Massstab
    for i in IDS:
        frei.MIN_LOCH_JE_BILD[i + "_1"] = frei.NIE if "hammer" in i or "plan" in i else 150   # weisse Helme bleiben
    with tempfile.TemporaryDirectory() as t:
        schneide_raster(quelle, 5, 2, IDS, Path(t))
        bilder = {i: frei.freistellen(Path(t) / f"{i}_1.jpg") for i in IDS}
    bilder = {i: b.crop(b.getbbox()) for i, b in bilder.items()}
    mass = HOCH / bilder["bau_plan_1"].height   # sie steht aufrecht, ohne Geraet ueber dem Kopf
    for i, b in bilder.items():
        b = fuesse_mitte(b.resize((max(1, round(b.width * mass)), max(1, round(b.height * mass))), Image.Resampling.LANCZOS))
        b.save(ziel / f"{i}.png")
        print(i, b.size)


if __name__ == "__main__":
    q = [p for p in (ROOT / "assets/bogen_roh").glob("bogen_BA1.*") if p.suffix != ".import"]
    if not q:
        sys.exit("assets/bogen_roh/bogen_BA1.* fehlt noch (Prompt: docs/bauarbeiter_bogen.md)")
    schneiden(q[0], ZIEL)
