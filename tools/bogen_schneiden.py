"""Sammelbilder (mehrere Gebaeude auf einem Bild) in einzelne Gebaeudebilder zerlegen.

assets/bogen_roh/bogen_<nr>.(png|jpg|jpeg|webp)  ->  assets/gebaeude_roh/<id>_1.jpg
Welche Gebaeude auf welchem Bogen sind, steht in tools/bilderbogen.json,
die Prompts dazu in docs/bilderbogen.md.

Aufruf:  python tools/bogen_schneiden.py        alle Boegen, deren Bilder noch fehlen
         python tools/bogen_schneiden.py 03     nur Bogen 03, vorhandene Rohbilder ersetzen
Danach:  python tools/gebaeude_freistellen.py
"""
import json
import sys
from collections import deque
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
QUELLE = ROOT / "assets" / "bogen_roh"
ZIEL = ROOT / "assets" / "gebaeude_roh"
RASTER = 4     # Suche auf einem verkleinerten Raster (schneller, schliesst kleine Luecken)
RAND = 12      # weisser Rand um jedes ausgeschnittene Bild


def teile_finden(motiv):
    """Zusammenhaengende Flaechen: Liste von (Punkte y, Punkte x)."""
    h, w = motiv.shape
    besucht = np.zeros_like(motiv)
    teile = []
    for sy, sx in zip(*np.nonzero(motiv)):
        if besucht[sy, sx]:
            continue
        besucht[sy, sx] = True
        q, punkte = deque([(sy, sx)]), []
        while q:
            y, x = q.popleft()
            punkte.append((y, x))
            for ny in (y - 1, y, y + 1):
                for nx in (x - 1, x, x + 1):
                    if 0 <= ny < h and 0 <= nx < w and motiv[ny, nx] and not besucht[ny, nx]:
                        besucht[ny, nx] = True
                        q.append((ny, nx))
        p = np.array(punkte)
        teile.append((p[:, 0], p[:, 1]))
    return teile


def schneide(pfad, spalten, reihen, ids):
    bild = np.asarray(Image.open(pfad).convert("RGB")).copy()
    hell = bild.min(axis=2).astype(int)
    bunt = bild.max(axis=2).astype(int) - hell
    motiv = (hell < 225) | (bunt > 30)
    h, w = (motiv.shape[0] // RASTER) * RASTER, (motiv.shape[1] // RASTER) * RASTER
    klein = motiv[:h, :w].reshape(h // RASTER, RASTER, w // RASTER, RASTER).sum(axis=(1, 3)) >= 3
    teile = teile_finden(klein)
    kh, kw = klein.shape
    feld = kh * kw / (spalten * reihen)
    gross = [t for t in teile if len(t[0]) > feld * 0.12]
    if len(gross) != len(ids):
        raise ValueError(f"{len(gross)} getrennte Gebaeude gefunden, erwartet {len(ids)}. "
                         "Gebaeude beruehren sich oder fehlen: Bild neu erzeugen.")
    mitte = [((t[0].min() + t[0].max()) / 2, (t[1].min() + t[1].max()) / 2) for t in gross]
    # Leserichtung: erst nach Hoehe in Reihen teilen, dann je Reihe von links nach rechts
    nach_hoehe = sorted(range(len(gross)), key=lambda i: mitte[i][0])
    folge = []
    for r in range(reihen):
        folge += sorted(nach_hoehe[r * spalten:(r + 1) * spalten], key=lambda i: mitte[i][1])
    # Kleine lose Teile (Rauch, Blaetter) zum naechsten Gebaeude, Kruemel weglassen
    wem = np.full(klein.shape, -1)
    for i, t in enumerate(gross):
        wem[t] = i
    for t in teile:
        if 4 <= len(t[0]) <= feld * 0.12:
            y, x = t[0].mean(), t[1].mean()
            abstand = [np.min((g[0] - y) ** 2 + (g[1] - x) ** 2) for g in gross]
            wem[t] = int(np.argmin(abstand))
    for nr, i in enumerate(folge):
        # Maske um ein Rasterfeld erweitern, damit weiche Raender erhalten bleiben
        m = np.pad(wem == i, 1)
        m = m[1:-1, 1:-1] | m[:-2, 1:-1] | m[2:, 1:-1] | m[1:-1, :-2] | m[1:-1, 2:]
        ys, xs = np.nonzero(m)
        y0, y1, x0, x1 = ys.min() * RASTER, (ys.max() + 1) * RASTER, xs.min() * RASTER, (xs.max() + 1) * RASTER
        voll = np.kron(m[ys.min():ys.max() + 1, xs.min():xs.max() + 1], np.ones((RASTER, RASTER), dtype=bool))
        aus = bild[y0:y1, x0:x1].copy()
        aus[~voll] = 255
        fertig = Image.new("RGB", (x1 - x0 + 2 * RAND, y1 - y0 + 2 * RAND), "white")
        fertig.paste(Image.fromarray(aus), (RAND, RAND))
        fertig.save(ZIEL / f"{ids[nr]}_1.jpg", quality=93)
        print(f"  {ids[nr]}: {x1 - x0}x{y1 - y0}" + ("  Achtung: klein, wird im Spiel unscharf" if x1 - x0 < 300 else ""))


if __name__ == "__main__":
    plan = json.loads((ROOT / "tools/bilderbogen.json").read_text(encoding="utf-8"))
    nur = [a.zfill(2) for a in sys.argv[1:]]
    ZIEL.mkdir(parents=True, exist_ok=True)
    for nr, b in plan.items():
        datei = [p for p in QUELLE.glob(f"bogen_{nr}.*") if p.suffix.lower() in (".png", ".jpg", ".jpeg", ".webp")]
        if not datei or (nur and nr not in nur):
            continue
        if not nur and all((ZIEL / f"{i}_1.jpg").exists() for i in b["ids"]):
            continue
        print(f"Bogen {nr}:")
        try:
            schneide(datei[0], b["spalten"], b["reihen"], b["ids"])
        except ValueError as e:
            print("  FEHLER:", e)
