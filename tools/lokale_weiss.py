"""Weisse Flecken zwischen den Lichterketten der drei Lokale wegnehmen (die Lampen sind gelblich und bleiben).
Nach jedem neuen Freistellen einmal laufen lassen, danach python tools/vorschau_bilder.py.   Aufruf:  python tools/lokale_weiss.py
"""
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter
from PIL.PngImagePlugin import PngInfo

ROOT = Path(__file__).resolve().parent.parent
ORTE = {"musikcafe_1": [(44, 296, 214, 385), (546, 215, 745, 400)], "oekoclub_1": [(502, 78, 662, 200)], "tanzlokal_1": [(634, 290, 768, 385)]}
for name, felder in ORTE.items():
    p = ROOT / "assets/gebaeude" / f"{name}.png"
    a = np.array(Image.open(p).convert("RGBA"))
    f = a[..., :3].astype(int)
    weiss = (f.min(axis=2) > 212) & (f.max(axis=2) - f.min(axis=2) < 20)
    wo = np.zeros(weiss.shape, bool)
    for x0, y0, x1, y1 in felder:
        wo[y0:y1, x0:x1] = True
    m = Image.fromarray(((weiss & wo) * 255).astype("uint8")).filter(ImageFilter.MaxFilter(3)).filter(ImageFilter.GaussianBlur(0.6))
    m = np.asarray(m).astype(float) / 255
    m[(f.max(axis=2) - f.min(axis=2) > 45) | (f.max(axis=2) < 120)] = 0   # Lampen, Kabel und Pflanzen bleiben
    a[..., 3] = (a[..., 3] * (1 - m)).astype("uint8")
    merker = PngInfo()
    merker.add_text("uebergang", "1")   # wie in uebergaenge.py: Rand ist schon weich
    Image.fromarray(a).save(p, pnginfo=merker)
    print(name, int((weiss & wo).sum()))
