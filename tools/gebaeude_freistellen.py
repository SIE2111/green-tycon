"""Gebaeude-Bilder freistellen.

Liest alle Bilder aus assets/gebaeude_roh/ (png, jpg, webp),
macht den weissen Hintergrund durchsichtig (nur die Flaeche, die vom Rand
her erreichbar ist - weisse Stellen IM Gebaeude bleiben erhalten),
schneidet auf das Grundstueck zu und speichert als PNG in assets/gebaeude/.

Aufruf (im Projektordner):  python tools/gebaeude_freistellen.py
"""
from collections import deque
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "assets" / "gebaeude_roh"
DST = ROOT / "assets" / "gebaeude"
MAX_BREITE = 768  # Zielbreite nach dem Zuschneiden (reicht fuer das Spiel)

HELL = 232      # ab dieser Helligkeit zaehlt ein Pixel als Hintergrund
WEICH = 200     # zwischen WEICH und HELL: halb durchsichtiger Rand


def freistellen(pfad: Path) -> Image.Image:
    img = Image.open(pfad).convert("RGBA")
    a = np.asarray(img).astype(np.int16)
    rgb = a[:, :, :3]
    hell = rgb.min(axis=2)                 # dunkelster Kanal
    bunt = rgb.max(axis=2) - rgb.min(axis=2)
    hinter = (hell >= HELL) & (bunt < 25)  # fast weiss, kaum Farbe
    rand = (hell >= WEICH) & (bunt < 35)

    h, w = hell.shape
    weg = np.zeros((h, w), dtype=bool)
    q = deque()
    for x in range(w):
        for y in (0, h - 1):
            if rand[y, x] and not weg[y, x]:
                weg[y, x] = True
                q.append((y, x))
    for y in range(h):
        for x in (0, w - 1):
            if rand[y, x] and not weg[y, x]:
                weg[y, x] = True
                q.append((y, x))
    while q:
        y, x = q.popleft()
        for ny, nx in ((y - 1, x), (y + 1, x), (y, x - 1), (y, x + 1)):
            if 0 <= ny < h and 0 <= nx < w and not weg[ny, nx] and rand[ny, nx]:
                weg[ny, nx] = True
                q.append((ny, nx))

    alpha = np.full((h, w), 255, dtype=np.int16)
    alpha[weg & hinter] = 0
    # weicher Uebergang am Rand
    weich = weg & ~hinter
    t = (hell[weich] - WEICH) / float(HELL - WEICH)
    alpha[weich] = (255 * (1.0 - np.clip(t, 0, 1))).astype(np.int16)

    out = a.copy()
    out[:, :, 3] = alpha
    res = Image.fromarray(out.astype(np.uint8), "RGBA")
    box = res.getchannel("A").point(lambda v: 255 if v > 40 else 0).getbbox()
    if box:
        res = res.crop(box)
    if res.width > MAX_BREITE:
        res = res.resize((MAX_BREITE, round(res.height * MAX_BREITE / res.width)), Image.LANCZOS)
    return res


def main() -> None:
    DST.mkdir(parents=True, exist_ok=True)
    dateien = [p for p in sorted(SRC.iterdir()) if p.suffix.lower() in (".png", ".jpg", ".jpeg", ".webp")]
    if not dateien:
        print("Keine Bilder in", SRC)
    for p in dateien:
        ziel = DST / (p.stem + ".png")
        bild = freistellen(p)
        bild.save(ziel)
        print(f"{p.name} -> {ziel.relative_to(ROOT)}  ({bild.width}x{bild.height})")


if __name__ == "__main__":
    main()
