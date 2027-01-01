"""Taenzer, Kletterer und Leute auf der Liege zuschneiden: assets/bogen_roh/bogen_M13, _M14, _M15 -> assets/verkehr
Prompt und Reihenfolge: docs/leute_bogen.md. Alle eines Bogens behalten denselben Massstab, Koerpermitte = Bildmitte.
Danach im Spiel importieren (Mipmaps an).   Aufruf (im Projektordner):  python tools/leute_schneiden.py
"""
import sys
import tempfile
from pathlib import Path

import numpy as np
from PIL import Image

import gebaeude_freistellen as frei
from artikel_schneiden import schneide_raster

ROOT = Path(__file__).resolve().parent.parent
LIEGT = [f"mensch_{n}_liegt" for n in ("arbeiter", "einkauf", "schulkind", "opa", "buero", "studentin", "jogger", "jute")]
# Bogen -> Spalten, Ids, Bild fuer den Massstab, dessen Hoehe
BOGEN = {
    "M13": (5, [f"tanz_{i}_{p}" for p in (1, 2) for i in range(1, 6)], "tanz_1_2", 200),
    "M14": (4, [f"{n}_{p}" for p in (1, 2) for n in ("kletter_1", "kletter_2", "kletter_3", "sichern")], "sichern_1", 200),
    "M15": (4, LIEGT, "mensch_arbeiter_liegt", 200),
    "M17": (4, [f"bergsteiger_{i}_{a}" for a in ("h", "v") for i in range(1, 5)], "bergsteiger_1_v", 200),   # docs/bergsteiger_kraftwerk_bogen.md
}


def koerper_mitte(b):
    a = np.asarray(b)[..., 3] > 128
    t = a[int(a.shape[0] * 0.38):int(a.shape[0] * 0.55)]
    m = (t.sum(axis=0) * np.arange(a.shape[1])).sum() / t.sum()
    halb = int(np.ceil(max(m, b.width - m)))
    neu = Image.new("RGBA", (halb * 2, b.height), (0, 0, 0, 0))
    neu.paste(b, (round(halb - m), 0))
    return neu


if __name__ == "__main__":
    frei.MAX_BREITE = 10 ** 6
    for name, (spalten, ids, mass_id, hoch) in BOGEN.items():
        if sys.argv[1:] and name not in sys.argv[1:]:   # python tools/leute_schneiden.py M17
            continue
        q = [p for p in (ROOT / "assets/bogen_roh").glob(f"bogen_{name}.*") if p.suffix != ".import"]
        if not q:
            print(f"bogen_{name} fehlt")
            continue
        for i in ids:   # weisse Schuhe und die Zeitung bleiben; bei Rollstuhl und Kletterern sind Luecken echte Loecher
            frei.MIN_LOCH_JE_BILD[i + "_1"] = 60 if "tanz_5" in i or "kletter" in i or "sichern" in i else frei.NIE if "buero" in i else 400
        with tempfile.TemporaryDirectory() as t:
            schneide_raster(q[0], spalten, 2, ids, Path(t))
            bilder = {i: frei.freistellen(Path(t) / f"{i}_1.jpg") for i in ids}
        bilder = {i: b.crop(b.getbbox()) for i, b in bilder.items()}
        mass = hoch / bilder[mass_id].height
        for i, b in bilder.items():
            b = b.resize((round(b.width * mass), round(b.height * mass)), Image.Resampling.LANCZOS)
            if name != "M15":
                b = koerper_mitte(b)
            b.save(ROOT / "assets/verkehr" / f"{i}.png")
            print(i, b.size)
