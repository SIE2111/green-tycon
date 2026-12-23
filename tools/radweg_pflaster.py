"""Radwege gepflastert, verschmutzt und uneben (Wunsch des Nutzers 23.12.2026).

assets/boden/strasse.png -> assets/boden/radweg.png (hellrotes Pflaster mit Schmutz, nahtlos)
assets/bogen_roh/radweg_glatt.png -> assets/gebaeude/radweg_1.png (Fahrradweg-Netz: rote Flaechen mit demselben Pflaster)

Aufruf (im Projektordner):  python tools/radweg_pflaster.py
"""
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
ROT = np.array([0.68, 0.45, 0.385])
KACHELN = 2.6          # so viele Kacheln deckt die Textur (TileWorld.TEXTUR_GROESSE)


def rauschen(n, grob, samen):
    """Nahtloses, weiches Rauschen von 0 bis 1"""
    r = np.random.default_rng(samen).normal(size=(n, n))
    f = np.hypot(*np.meshgrid(np.fft.fftfreq(n) * n, np.fft.fftfreq(n) * n))
    w = np.fft.ifft2(np.fft.fft2(r) * np.exp(-(f / grob) ** 2)).real
    w = (w - w.mean()) / w.std()
    return np.clip(0.5 + w * 0.25, 0, 1)


def textur():
    stein = np.asarray(Image.open(ROOT / "assets/boden/strasse.png").convert("RGB")).astype(float) / 255
    stein = np.tile(stein, (2, 2, 1))
    n = stein.shape[0]
    hell = stein.mean(axis=2, keepdims=True)
    rel = np.clip(0.5 + 0.55 * hell / hell.mean(), 0.45, 1.3)            # Fugen dunkel, Steine verschieden hell
    ton = stein / hell                                                     # jeder Stein etwas anders gefaerbt
    farbe = ROT * rel * (0.55 + 0.45 * ton)
    fleck = rauschen(n, 9, 1)[..., None]                                   # grosse, ausgebleichte und dunkle Flecken
    farbe = farbe * (0.80 + 0.36 * fleck)
    dreck = np.clip((rauschen(n, 22, 2) - 0.52) * 2.6, 0, 0.65)[..., None]  # Erde und Staub
    farbe = farbe * (1 - dreck) + np.array([0.47, 0.40, 0.31]) * rel * dreck
    moos = np.clip((rauschen(n, 14, 3) - 0.68) * 3.0, 0, 0.5)[..., None] * (rel < 0.92)
    farbe = farbe * (1 - moos) + np.array([0.36, 0.42, 0.24]) * moos
    return np.clip(farbe, 0, 1)


def anteil(maske, r):
    """Wie voll ist das Quadrat (2r+1) rund um jeden Punkt"""
    c = np.pad(maske.astype(float), r + 1).cumsum(0).cumsum(1)
    k = 2 * r + 1
    s = c[k:, k:] - c[:-k, k:] - c[k:, :-k] + c[:-k, :-k]
    return s[:maske.shape[0], :maske.shape[1]].round(3) / k ** 2


def netz_bild(tex):
    im = np.asarray(Image.open(ROOT / "assets/bogen_roh/radweg_glatt.png").convert("RGBA")).astype(float) / 255
    h, w = im.shape[:2]
    r, g, b = im[..., 0], im[..., 1], im[..., 2]
    rot = (r > 0.55) & (r - g > 0.22) & (np.abs(g - b) < 0.12) & (im[..., 3] > 0.9)
    # nur grosse zusammenhaengende Flaechen: Raeder und Blumen bleiben, wie sie sind
    kern = anteil(rot, 6) > 0.8
    rot = rot & (anteil(kern, 9) > 0)
    y, x = np.mgrid[0:h, 0:w]
    a = x / (w / 2) + (y - h) / (w / 4)     # Bildpunkt -> Kachel (2x2-Bild, untere Spitze = 2, 2)
    b2 = -x / (w / 2) + (y - h) / (w / 4)
    n = tex.shape[0]
    t = tex[(b2 / KACHELN * n).astype(int) % n, (a / KACHELN * n).astype(int) % n]
    mal = im[..., :3].copy()
    schatten = np.clip(mal.mean(axis=2, keepdims=True) / np.median(mal[rot].mean(axis=1)), 0.5, 1.1)
    mal[rot] = np.clip(t * schatten, 0, 1)[rot]
    im[..., :3] = mal
    return Image.fromarray((im * 255).round().astype(np.uint8), "RGBA")


if __name__ == "__main__":
    t = textur()
    Image.fromarray((t * 255).round().astype(np.uint8), "RGB").save(ROOT / "assets/boden/radweg.png")
    netz_bild(t).save(ROOT / "assets/gebaeude/radweg_1.png")
    print("radweg.png und radweg_1.png fertig")
