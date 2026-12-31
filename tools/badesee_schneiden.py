"""Badesee (Bogen B6), Badeanstalt (Bogen 45) und Badegaeste (Bogen M16, Magenta) zuschneiden.
Prompts: docs/badesee_bogen.md. Danach im Spiel importieren (Mipmaps an).   Aufruf: python tools/badesee_schneiden.py
"""
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
ROH = ROOT / "assets/bogen_roh"
HOCH = 200          # stehende Figur in Bildpunkten
SPALTE_REIHE = (4, 3)


def aquarell(name, breite, loecher=()):
    """Papierweiss aus dem zarten Rand herausrechnen; alles, was der Hintergrund nicht erreicht, bleibt voll."""
    a = np.asarray(Image.open(ROH / name).convert("RGB")).astype(float)
    deck = np.clip((250 - a.min(2)) / 55.0, 0, 1)
    marke = Image.fromarray(np.where(deck < 0.98, 0, 255).astype(np.uint8)).copy()
    for p in [(0, 0), *loecher]:
        ImageDraw.floodfill(marke, p, 128)
    draussen = np.asarray(marke) == 128
    deck[~draussen] = 1
    rgb = np.clip((a - 255 * (1 - deck[..., None])) / np.maximum(deck[..., None], 0.05), 0, 255)
    # Blasser Rasen am Rand laeuft weich aus
    weich = np.asarray(Image.fromarray((deck * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(a.shape[1] / 110))) / 255.0
    blass = np.clip((a.min(2) - 90) / 50.0, 0, 1) * np.clip((a[..., 1] - a[..., 0] + 4) / 8.0, 0, 1)
    deck *= 1 - blass * (1 - np.clip((weich - 0.55) / 0.42, 0, 1))
    b = Image.fromarray(np.dstack([rgb, np.where(deck < 0.06, 0, deck) * 255]).astype(np.uint8), "RGBA")
    b = b.crop(b.getchannel("A").point(lambda v: 255 if v > 90 else 0).getbbox())
    return b.resize((breite, round(b.height * breite / b.width)), Image.LANCZOS)


def see():
    b = aquarell("bogen_B6.jpg", 1800)
    b.save(ROOT / "assets/landschaft/badesee.png")
    print("badesee", b.size)


def anstalt():
    b = aquarell("bogen_45.jpg", 768, [(1586, 814)])   # Luecke zwischen Pfosten und Hecke
    b.save(ROOT / "assets/gebaeude/badeanstalt_1.png")
    print("badeanstalt_1", b.size, "Masse in scripts/KantenDaten.gd von Hand")


def gaeste():
    a = np.asarray(Image.open(ROH / "bogen_M16.jpg").convert("RGB")).astype(float)
    mag = np.clip((np.minimum(a[..., 0], a[..., 2]) - a[..., 1] - 60) / 150.0, 0, 1)
    deck = 1 - mag
    rgb = np.clip((a - np.array([255, 0, 255]) * mag[..., None]) / np.maximum(deck[..., None], 0.05), 0, 255)
    zuviel = np.maximum(0, np.minimum(rgb[..., 0], rgb[..., 2]) - rgb[..., 1] - 12) * (deck < 0.97)   # rosa Saum
    rgb[..., 0] -= zuviel
    rgb[..., 2] -= zuviel
    alles = Image.fromarray(np.dstack([rgb, np.where(deck < 0.12, 0, deck) * 255]).astype(np.uint8), "RGBA")
    sp, rh = SPALTE_REIHE
    fw, fh = alles.width / sp, alles.height / rh
    mass = None
    for r, art in enumerate(["geht", "schwimmt", "liegt"]):
        for s in range(sp):
            t = alles.crop((round(s * fw), round(r * fh), round((s + 1) * fw), round((r + 1) * fh)))
            t = t.crop(t.getchannel("A").point(lambda v: 255 if v > 60 else 0).getbbox())
            mass = mass or HOCH / t.height
            t = t.resize((round(t.width * mass), round(t.height * mass)), Image.LANCZOS)
            t.save(ROOT / f"assets/verkehr/bad_{s + 1}_{art}.png")
            print(f"bad_{s + 1}_{art}", t.size)


if __name__ == "__main__":
    see()
    anstalt()
    gaeste()
