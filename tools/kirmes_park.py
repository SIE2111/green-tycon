"""Vergnuegungspark aus Bogen K1 (Hintergrund Magenta, ohne Gondeln und Zug) freistellen.

assets/bogen_roh/bogen_K1.* -> assets/gebaeude/vergnuegungspark_1.png und assets/kirmes/. Zwischen den duennen Speichen mischt sich
das Magenta in die Kanten; hier wird es herausgerechnet, statt nur hart abzuschneiden.
Danach: tools/uebergaenge.py (Rand weich) und tools/kirmes_bewegung.py (Rad und Schiene).
"""
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
BREITE = 1000


def frei(pfad):
    c = np.asarray(Image.open(pfad).convert("RGB")).astype(float)
    grund = np.median(c[:60, :60].reshape(-1, 3), axis=0)
    pink = np.minimum(c[..., 0], c[..., 2]) - c[..., 1]
    voll = min(grund[0], grund[2]) - grund[1]
    a = 1 - np.clip((pink - 14) / (voll - 14), 0, 1)   # Rosa in Blumen und Karussell ist viel schwaecher und bleibt
    a = np.where(a < 0.12, 0, a)
    rgb = np.clip((c - (1 - a[..., None]) * grund) / np.maximum(a[..., None], 0.12), 0, 255)
    rest = np.clip(np.minimum(rgb[..., 0], rgb[..., 2]) - rgb[..., 1], 0, 255) * (a < 1)
    rgb[..., 0] -= rest
    rgb[..., 2] -= rest
    # mit Deckkraft malnehmen, verkleinern, wieder teilen: sonst dunkle oder rosa Saeume
    p = np.dstack([rgb * a[..., None], a * 255])
    k = Image.fromarray((a * 255).astype(np.uint8)).point(lambda v: 255 if v > 60 else 0).getbbox()
    h = round((k[3] - k[1]) * BREITE / (k[2] - k[0]))
    kan = [np.asarray(Image.fromarray(p[..., i].astype(np.float32), "F").crop(k).resize((BREITE, h), Image.Resampling.LANCZOS)) for i in range(4)]
    al = np.clip(kan[3], 0, 255)
    aus = np.dstack([np.clip(kan[i] / np.maximum(al / 255, 0.02), 0, 255) for i in range(3)] + [al])
    return Image.fromarray(aus.round().astype(np.uint8), "RGBA")


if __name__ == "__main__":
    q = [p for p in (ROOT / "assets/bogen_roh").glob("bogen_K1.*") if p.suffix != ".import"][0]
    b = frei(q)
    b.save(ROOT / "assets/gebaeude/vergnuegungspark_1.png")
    b.save(ROOT / "assets/kirmes/vergnuegungspark.png")
    print(b.size)
