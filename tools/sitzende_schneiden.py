"""Menschen auf der Bank zuschneiden: assets/bogen_roh/bogen_M11.* -> assets/verkehr/<id>_sitzt.png
Prompt und Reihenfolge: docs/sitzende_bogen.md.  Aufruf (im Projektordner):  python tools/sitzende_schneiden.py
"""
import tempfile
from pathlib import Path

import gebaeude_freistellen as frei
from artikel_schneiden import schneide_raster

ROOT = Path(__file__).resolve().parent.parent
IDS = ["mensch_" + n + "_sitzt" for n in
       ("arbeiter", "einkauf", "schulkind", "opa", "buero", "studentin", "jogger", "jute")]

if __name__ == "__main__":
    quelle = [p for p in (ROOT / "assets/bogen_roh").glob("bogen_M11.*") if p.suffix != ".import"]
    if not quelle:
        raise SystemExit("assets/bogen_roh/bogen_M11.* fehlt (docs/sitzende_bogen.md)")
    for i in IDS:
        frei.MIN_LOCH_JE_BILD[i + "_1"] = 150
    with tempfile.TemporaryDirectory() as t:
        schneide_raster(quelle[0], 4, 2, IDS, Path(t))
        for i in IDS:
            bild = frei.freistellen(Path(t) / f"{i}_1.jpg")
            bild = bild.crop(bild.getbbox())
            bild.thumbnail((224, 224))
            bild.save(ROOT / "assets/verkehr" / f"{i}.png")
            print(i, bild.size)
