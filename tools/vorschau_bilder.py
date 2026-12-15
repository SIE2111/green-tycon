"""Kleine Vorschaubilder fuer das Bauen-Fenster: assets/gebaeude/<id>_1.png -> assets/gebaeude_klein/<id>.png

Die grossen Bilder zu laden dauert auf langsamen Rechnern mehrere Sekunden. Laeuft am Ende von
gebaeude_freistellen.py automatisch mit.

Aufruf (im Projektordner):  python tools/vorschau_bilder.py
"""
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
HOEHE = 168   # doppelt so hoch wie in der Karte


def main() -> None:
    ziel = ROOT / "assets" / "gebaeude_klein"
    ziel.mkdir(exist_ok=True)
    n = 0
    for p in sorted((ROOT / "assets" / "gebaeude").glob("*_1.png")):
        z = ziel / (p.stem[:-2] + ".png")
        if z.exists() and z.stat().st_mtime >= p.stat().st_mtime:
            continue
        bild = Image.open(p).convert("RGBA")
        bild.thumbnail((HOEHE * 2, HOEHE), Image.Resampling.LANCZOS)
        bild.save(z, optimize=True)
        n += 1
    print(n, "Vorschaubilder neu")


if __name__ == "__main__":
    main()
