"""Autos, Busse und Laster genau von vorn und von hinten: assets/bogen_roh/bogen_V15.* und V16.*
-> assets/verkehr/<id>_vorn.png und _hinten.png, dazu die anderen Lackfarben <id>_f1_vorn.png ...

Prompts in docs/verkehr_ansichten.md. Aufruf (im Projektordner):  python tools/ansichten_schneiden.py
"""
import sys

from PIL import Image

import weide_schneiden as weide
from verkehr_schneiden import LACK, ROOT, ZIEL, umlackieren

BOEGEN = {
    "V15": ["bus_alt", "auto_klein_alt", "auto_limousine_alt", "auto_kombi_alt"],
    "V16": ["laster_koffer_alt", "laster_pritsche", "lieferwagen_alt", "muellwagen"],
}

if __name__ == "__main__":
    for nr, ids in BOEGEN.items():
        if len(sys.argv) > 1 and nr not in sys.argv[1:]:   # nur die genannten Boegen
            continue
        quelle = [p for p in (ROOT / "assets/bogen_roh").glob(f"bogen_{nr}.*") if p.suffix != ".import"]
        if not quelle:
            continue
        weide.schneide(quelle[0], 4, 2, [i + "_vorn" for i in ids] + [i + "_hinten" for i in ids], ZIEL)
        for i in ids:
            for seite in ("vorn", "hinten"):
                ort = ZIEL / f"{i}_{seite}.png"
                bild = Image.open(ort).convert("RGBA")
                bild.thumbnail((224, 224), Image.LANCZOS)
                bild.save(ort)
                for n, (neu, satt) in enumerate(LACK.get(i, (0, []))[1], 1):
                    umlackieren(bild, LACK[i][0], neu, satt).save(ZIEL / f"{i}_f{n}_{seite}.png")
