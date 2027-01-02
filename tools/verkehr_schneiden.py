"""Menschen und Fahrzeuge zuschneiden: assets/bogen_roh/bogen_<V|M|R><nr>.* -> assets/verkehr/<id>_v.png und _h.png

Obere Reihe = von vorn (_v, nach rechts unten), untere Reihe = von hinten (_h, nach rechts oben).
Von einigen Autos entstehen zusaetzlich andere Lackfarben: <id>_f1_v.png, <id>_f2_v.png ...

Aufruf (im Projektordner):  python tools/verkehr_schneiden.py       alles, was noch fehlt
                            python tools/verkehr_schneiden.py V1    nur diese, vorhandene ersetzen
"""
import sys
import tempfile
from pathlib import Path

import numpy as np
from PIL import Image

import gebaeude_freistellen as frei
from artikel_schneiden import schneide_raster
from verkehrsbogen import BOGEN

ROOT = Path(__file__).resolve().parent.parent
ZIEL = ROOT / "assets" / "verkehr"
GROESSE = 224
SPIEGELN = {"muellwagen_v"}   # von Gemini nach links statt nach rechts gezeichnet
# id -> (Lackfarbe im Bild, neue Farben), als Farbton 0-255 (PIL-HSV) und Saettigungs-Faktor
LACK = {
    "auto_klein_alt": (12, [(145, 0.7), (32, 0.9)]),
    "auto_limousine_alt": (54, [(5, 1.3), (150, 1.2)]),
    "auto_klein": (1, [(150, 0.9), (85, 0.5)]),
    "auto_van": (153, [(0, 0.9), (95, 0.7)]),
    "eauto_klein": (110, [(30, 1.6), (8, 1.4)]),
}


def umlackieren(bild, ton, neu, satt):
    a = np.asarray(bild)
    hsv = np.asarray(bild.convert("RGB").convert("HSV")).astype(int)
    abstand = np.abs((hsv[..., 0] - ton + 128) % 256 - 128)
    lack = (abstand < 22) & (hsv[..., 1] > (28 if ton in (54, 110) else 55))
    hsv[..., 0] = np.where(lack, neu, hsv[..., 0])
    hsv[..., 1] = np.where(lack, np.clip(hsv[..., 1] * satt, 0, 235), hsv[..., 1])
    rgb = np.asarray(Image.fromarray(hsv.astype(np.uint8), "HSV").convert("RGB"))
    return Image.fromarray(np.dstack([rgb, a[..., 3]]), "RGBA")


if __name__ == "__main__":
    ZIEL.mkdir(exist_ok=True)
    nur = sys.argv[1:]
    for nr, (titel, art, fig) in BOGEN.items():
        quelle = [p for p in (ROOT / "assets/bogen_roh").glob(f"bogen_{nr}.*") if p.suffix != ".import"]
        ids = [f[0] + "_v" for f in fig] + [f[0] + "_h" for f in fig]
        if not quelle or (nr not in nur if nur else all((ZIEL / f"{i}.png").exists() for i in ids)):
            continue
        print(f"Bogen {nr}: {titel}")
        for i in ids:   # Fahrzeuge haben keine Durchblicke, Raeder und Menschen schon
            frei.MIN_LOCH_JE_BILD[i + "_1"] = frei.NIE if art in ("auto", "boot") else 20 if nr == "R2" else 150   # R2: auch zwischen den Speichen frei
        with tempfile.TemporaryDirectory() as t:
            schneide_raster(quelle[0], len(fig), 2, ids, Path(t))
            for i in ids:
                bild = frei.freistellen(Path(t) / f"{i}_1.jpg")
                bild = bild.crop(bild.getbbox())
                if i in SPIEGELN:
                    bild = bild.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
                bild.thumbnail((GROESSE, GROESSE), Image.Resampling.LANCZOS)
                bild.save(ZIEL / f"{i}.png")
                basis, seite = i[:-2], i[-2:]
                if basis in LACK:
                    ton, farben = LACK[basis]
                    for n, (neu, satt) in enumerate(farben, 1):
                        umlackieren(bild, ton, neu, satt).save(ZIEL / f"{basis}_f{n}{seite}.png")
