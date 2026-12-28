"""Schneidet die Marktstaende (docs/markt_bogen.md) aus assets/bogen_roh/bogen_39 und bogen_40 nach assets/markt/.
Weiss wird durchsichtig, auch zwischen den Pfosten; weisse Kleidung, Milch und Streifen bleiben."""
from pathlib import Path
import numpy as np
from PIL import Image


def inseln(maske):
    """Zusammenhaengende Flaechen: Nummer je Punkt und Groesse je Nummer"""
    h, b = maske.shape
    offen = bytearray(maske.astype(np.uint8).tobytes())
    nummer = np.zeros(h * b, np.int32)
    groesse = [0]
    for start in np.flatnonzero(maske):
        if not offen[start]:
            continue
        offen[start] = 0
        stapel, feld = [int(start)], []
        while stapel:
            p = stapel.pop()
            feld.append(p)
            x = p % b
            for q in ((p - 1) if x else -1, (p + 1) if x < b - 1 else -1, p - b, p + b):
                if 0 <= q < h * b and offen[q]:
                    offen[q] = 0
                    stapel.append(q)
        nummer[feld] = len(groesse)
        groesse.append(len(feld))
    return nummer.reshape(h, b), np.array(groesse)


def dicker(maske, n):
    for _ in range(n):
        m = maske.copy()
        m[1:] |= maske[:-1]; m[:-1] |= maske[1:]; m[:, 1:] |= maske[:, :-1]; m[:, :-1] |= maske[:, 1:]
        maske = m
    return maske


BASIS = Path(__file__).resolve().parent.parent / "assets"
(BASIS / "markt").mkdir(exist_ok=True)
for nr, ende in ((39, ""), (40, "_2000")):
    datei = next((BASIS / "bogen_roh").glob(f"bogen_{nr}.*"))
    bild = np.asarray(Image.open(datei).convert("RGB")).astype(float)
    hoch, breit = bild.shape[:2]
    hell = bild.min(axis=2)
    teile, gross = inseln(hell > 247)
    gross[0] = 0
    weg = (gross > breit * hoch * 0.00012)[teile]
    for _ in range(8):   # helle Flecken am Rand (JPG) gehoeren auch zum Hintergrund
        weg |= dicker(weg, 1) & (hell > 234)
    # weicher Rand: was direkt am Hintergrund liegt und fast weiss ist, wird halb durchsichtig
    nah = dicker(weg, 2) & ~weg
    alpha = np.where(weg, 0.0, 1.0)
    alpha[nah] = np.clip((255 - hell[nah]) / 90.0, 0, 1)
    a = np.maximum(alpha, 0.01)[..., None]
    farbe = np.where(nah[..., None], np.clip((bild - 255 * (1 - a)) / a, 0, 255), bild)
    ganz = np.dstack([farbe, alpha * 255]).round().astype(np.uint8)
    for i in range(6):
        x, y = i % 3, i // 3
        feld = ganz[y * hoch // 2:(y + 1) * hoch // 2, x * breit // 3:(x + 1) * breit // 3].copy()
        teil, werte = inseln(feld[..., 3] > 40)
        feld[~dicker(teil == int(np.argmax(werte)), 2)] = 0   # nur der Stand, keine Flecken
        im = Image.fromarray(feld)
        im = im.crop(im.getbbox())
        im.thumbnail((360, 420), Image.LANCZOS)
        im.save(BASIS / "markt" / f"stand_{i + 1}{ende}.png")
        print(im.size, f"stand_{i + 1}{ende}")
