"""Nimmt die hellgruene, eckige Rasenplatte unter Bank, Tisch, Muelleimer, Liege und Tulpenbeet weg (Wunsch des
Nutzers 27.12.2026: natuerlicher). Der Schatten bleibt als weicher dunkler Fleck, so stehen die Dinge auf jeder Wiese.

Aufruf im Projektordner: python tools/moebel_rasen.py   (je Bild nur einmal, Merker im PNG)
"""
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter
from PIL.PngImagePlugin import PngInfo

ORDNER = Path(__file__).resolve().parent.parent / "assets" / "landschaft"
MARKE = "rasen_weg"
# Bild -> Kaesten (Anteile links, oben, rechts, unten), in denen Gruen zum Ding gehoert
BILDER = {"bank": [], "gartentisch": [(0.60, 0.50, 0.815, 0.635)], "muelleimer": [], "liege": [], "beet_tulpen": "rund"}
WEISS = ("bank", "muelleimer", "beet_sonnenblumen")   # weisse Reste vom Freistellen zwischen den Teilen


def weich(m, r):
    return np.asarray(Image.fromarray((m * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(r))) / 255.0


for name in sorted(set(BILDER) | set(WEISS)):
    pfad = ORDNER / f"{name}.png"
    bild = Image.open(pfad)
    if MARKE in bild.info:
        continue
    a = np.asarray(bild.convert("RGBA")).astype(float)
    h, w = a.shape[:2]
    r, g, b, alpha = a[..., 0], a[..., 1], a[..., 2], a[..., 3]
    if name in WEISS:
        w_m = (a[..., :3].min(2) > 222) & (a[..., :3].max(2) - a[..., :3].min(2) < 20)
        alpha = alpha * (1 - np.clip(weich(w_m, 1.0) * 2.2, 0, 1))
    if name in BILDER:
        rasen = (g > r + 4) & (g - b > 45) & (r > 62) & (r > g * (0.77 if name == "bank" else 0.7))
        yy, xx = np.mgrid[0:h, 0:w]
        if BILDER[name] == "rund":   # Beet mit Steinring: innen bleibt alles
            rasen &= ((xx / w - 0.5) / 0.285) ** 2 + ((yy / h - 0.56) / 0.27) ** 2 > 1
            rasen &= ~((yy < h * 0.5) & (abs(xx / w - 0.5) < 0.2))
        for x0, y0, x1, y1 in [] if BILDER[name] == "rund" else BILDER[name]:
            rasen &= ~((xx > x0 * w) & (xx < x1 * w) & (yy > y0 * h) & (yy < y1 * h))
        # Grashalme (duenn, dunkler) gehoeren dazu, alles andere bleibt
        zu = Image.fromarray((rasen * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(5)).filter(ImageFilter.MinFilter(5))
        rasen |= (np.asarray(zu) > 0) & (g > r) & (g - b > 25) & (r > g * (0.77 if name == "bank" else 0.66))
        weg = np.clip(weich(rasen, 0.8) * 1.6, 0, 1)
        hell = 0.3 * r + 0.6 * g + 0.1 * b
        schatten = weich(rasen & (hell < 150), 4.0) * 0.42
        neu = alpha * (1 - weg)
        s = 255 * schatten * weg * (alpha > 0)
        aus = np.maximum(neu + s * (1 - neu / 255), 1e-3)
        for k in range(3):
            a[..., k] = (a[..., k] * neu + np.array([26, 38, 18])[k] * s * (1 - neu / 255)) / aus
        alpha = neu + s * (1 - neu / 255)
        # duenne Reste der Rasenkante: weg, was nicht an etwas Groesserem haengt
        fest = Image.fromarray(((neu > 110) * 255).astype(np.uint8)).filter(ImageFilter.MinFilter(5)).filter(ImageFilter.MaxFilter(13))
        alpha = np.where(np.asarray(fest) > 0, alpha, s)
    a[..., 3] = alpha
    info = PngInfo()
    for k, v in bild.info.items():
        if isinstance(v, str):
            info.add_text(k, v)
    info.add_text(MARKE, "1")
    Image.fromarray(np.clip(a, 0, 255).round().astype(np.uint8), "RGBA").save(pfad, pnginfo=info)
    print(name)
