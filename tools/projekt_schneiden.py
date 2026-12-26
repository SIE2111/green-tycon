"""Bilder der Stadt-Projekte zuschneiden (docs/projekte_bogen.md).

assets/bogen_roh/bogen_P1.*  ->  assets/verkehr/strassenbahn_v.png und _h.png
assets/bogen_roh/bogen_P2.*  ->  assets/landschaft/<id>.png (4 x 2 Dinge)

Aufruf (im Projektordner):  python tools/projekt_schneiden.py
"""
import tempfile
from pathlib import Path

import numpy as np
from PIL import Image

import artikel_schneiden as artikel
import gebaeude_freistellen as frei

ROOT = artikel.ROOT
IDS = ["natriumlampe", "led_lampe", "ladestation", "biotonne", "heizzentrale", "moor", "regenbeet", "elektrolyseur"]
HOCH = {"natriumlampe": 256, "led_lampe": 256, "ladestation": 160, "biotonne": 128,
        "heizzentrale": 256, "moor": 200, "regenbeet": 160, "elektrolyseur": 256}


def schneide(teil, name, ordner, durchblick=False):
    pfad = Path(ordner) / f"{name}.png"
    teil.save(pfad)
    frei.MIN_LOCH_JE_BILD[name] = 200 if durchblick else frei.NIE   # Durchblicke nur bei der Bahn (Stromabnehmer)
    b = frei.freistellen(pfad)
    return b.crop(b.getbbox())


with tempfile.TemporaryDirectory() as t:
    p1 = Image.open(artikel.finde("bogen_P1")).convert("RGB")
    for name, x0 in (("strassenbahn_v", 0), ("strassenbahn_h", p1.width // 2)):
        b = schneide(p1.crop((x0, 0, x0 + p1.width // 2, p1.height)), name, t, True)
        b.resize((384, round(b.height * 384 / b.width)), Image.LANCZOS).save(ROOT / f"assets/verkehr/{name}.png")
    p2 = Image.open(artikel.finde("bogen_P2")).convert("RGB")
    bw, bh = p2.width // 4, p2.height // 2
    for i, name in enumerate(IDS):
        x, y = i % 4, i // 4
        b = schneide(p2.crop((x * bw, y * bh, (x + 1) * bw, (y + 1) * bh)), name, t)
        if name == "natriumlampe":   # der gemalte Lichtschein wird fleckig: weg damit, das Spiel zeichnet ihn
            a = np.array(b)   # alles unter dem Lampenkopf (rechts vom Mast) ist nur Schein
            h0, w0 = a.shape[:2]
            a[int(h0 * 0.105):int(h0 * 0.45), int(w0 * 0.3):, 3] = 0
            b = Image.fromarray(a)
            b = b.crop(b.getbbox())
        h = HOCH[name]
        b.resize((round(b.width * h / b.height), h), Image.LANCZOS).save(ROOT / f"assets/landschaft/{name}.png")
