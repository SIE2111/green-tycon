"""Schneidet die zwei Deich-Streifen (docs/deich_bogen.md) aus assets/bogen_roh/bogen_Deich1.* nach assets/spiele/.

Das Muster im Bild wiederholt sich: gesucht wird die Laenge, nach der es wieder gleich aussieht, genau ein solches
Stueck wird ausgeschnitten und an der Naht ueberblendet. Aufruf im Projektordner: python tools/deich_schneiden.py
"""
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
pfad = next(ROOT.glob("assets/bogen_roh/bogen_Deich1.*"))
a = np.asarray(Image.open(pfad).convert("RGB")).astype(float)
pink = np.minimum(a[..., 0], a[..., 2]) - a[..., 1]
voll = (pink < 60).mean(1) > 0.03
voll &= a.min(axis=(1, 2)) < 200          # weisser Rand unten zaehlt nicht
kanten = np.nonzero(np.diff(np.r_[0, voll.astype(int), 0]))[0].reshape(-1, 2)
streifen = [k for k in kanten if k[1] - k[0] > 100]
assert len(streifen) == 2, streifen
for name, (y0, y1) in zip(("deich_wasser", "deich_land"), streifen):
    s, p = a[y0:y1 - 2], pink[y0:y1 - 2]
    w = s.shape[1]
    fehler = {d: np.abs(s[:, 20:20 + w // 2] - s[:, 20 + d:20 + d + w // 2]).mean() for d in range(300, w // 2 - 40)}
    lang = min(fehler, key=fehler.get)
    x0, naht = 60, 24
    deckung = np.clip((130 - p) / 90, 0, 1)
    farbe = s.copy()
    for k in (0, 2):                       # pinken Saum entfaerben
        farbe[..., k] = np.where(p > 20, np.minimum(farbe[..., k], farbe[..., 1] * (0.92 if k == 0 else 0.55)), farbe[..., k])
    alles = np.dstack([farbe, deckung * 255])
    stueck = alles[:, x0:x0 + lang].copy()
    t = np.linspace(0, 1, naht)[None, :, None]
    stueck[:, -naht:] = stueck[:, -naht:] * (1 - t) + alles[:, x0 - naht:x0] * t
    Image.fromarray(stueck.round().astype(np.uint8), "RGBA").save(ROOT / "assets" / "spiele" / f"{name}.png")
    print(name, stueck.shape, "wiederholt sich nach", lang, "Fehler %.1f" % fehler[lang])
