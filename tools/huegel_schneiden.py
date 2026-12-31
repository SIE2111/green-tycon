"""Huegel und Steine (Bogen H2) zuschneiden: Papierweiss weg, eckige Raender weich, Gras so gruen wie die Wiese im Spiel.
Prompt: docs/huegel_bogen.md. Danach importieren (Mipmaps an).   Aufruf: python tools/huegel_schneiden.py
"""
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
# Name -> linke, rechte und vordere Ecke der Raute im Bild (x, x, y), Rand hinten weich (sonst waere die Kuppe weg)
TEILE = {
    "huegel_2": (52, 970, 868, True),
    "huegel_3": (1074, 1994, 868, False),
    "huegel_4": (52, 972, 1784, False),
    "steine_1": (1074, 1994, 1784, True),
}


def weich(x):
    x = np.clip(x, 0, 1)
    return x * x * (3 - 2 * x)


def teil(bild, name, links, rechts, unten, hinten):
    b = rechts - links
    t = Image.new("RGB", (b, b), "white")
    hoch = min(b, 620)   # darueber beginnt schon das Bild der Reihe davor oder der Rand
    t.paste(bild.crop((links, unten - hoch, rechts, unten)), (0, b - hoch))
    a = np.asarray(t).astype(float)
    marke = Image.fromarray(np.where(a.min(2) > 236, 0, 255).astype(np.uint8)).copy()
    for p in [(0, 0), (b - 1, 0), (0, b - 1), (b - 1, b - 1)]:
        ImageDraw.floodfill(marke, p, 128)
    deck = np.where(np.asarray(marke) == 128, np.clip((252 - a.min(2)) / 60.0, 0, 1), 1.0)
    rgb = np.clip((a - 255 * (1 - deck[..., None])) / np.maximum(deck[..., None], 0.05), 0, 255)
    y, x = np.mgrid[0:b, 0:b]
    u = np.abs(x - b / 2) / (b / 2)
    v = (y - b * 0.75) / (b / 4)
    m = u + np.abs(v)
    rand = weich((1 - m) / 0.34)
    if not hinten:
        rand = np.where(v < 0, weich((1 - u) / 0.34), rand)
    gras = weich((rgb[..., 1] - np.maximum(rgb[..., 0], rgb[..., 2]) - 2) / 16.0)
    rgb *= 1 - gras[..., None] * (1 - np.array([0.72, 0.96, 0.62]))
    aus = Image.fromarray(np.dstack([rgb, deck * rand * 255]).astype(np.uint8), "RGBA")
    oben = aus.getchannel("A").point(lambda w: 255 if w > 20 else 0).getbbox()[1]
    aus = aus.crop((0, oben, b, b)).resize((640, round((b - oben) * 640 / b)), Image.LANCZOS)
    aus.save(ROOT / f"assets/landschaft/{name}.png")
    print(name, aus.size)


if __name__ == "__main__":
    bogen = Image.open(ROOT / "assets/bogen_roh/bogen_H2.jpg").convert("RGB")
    for n, w in TEILE.items():
        teil(bogen, n, *w)
