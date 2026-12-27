# -*- coding: utf-8 -*-
"""Bagger-Teile aus Bogen S7: schneiden, am grossen Arm das mitgemalte Stueck Stiel und die Kolbenstange
wegnehmen (die zeichnet scripts/FlussBau.gd beweglich) und pinke Reste entfaerben.
Aufruf: python tools/bagger_teile.py"""
import numpy as np
from PIL import Image

import weide_schneiden as w

ZIEL = w.ROOT / "assets" / "spiele"
NAMEN = w.BOEGEN["bogen_S7"][2]

w.schneide(next((w.ROOT / "assets" / "bogen_roh").glob("bogen_S7.*")), 3, 3, NAMEN, ZIEL)
for name in NAMEN:
    a = np.array(Image.open(ZIEL / f"{name}.png").convert("RGBA")).astype(int)
    if name != "taucher":
        g = a[:, :, 1]
        pink = np.minimum(a[:, :, 0], a[:, :, 2]) - g > 10
        for k in (0, 2):
            a[:, :, k][pink] = g[pink]
    if name == "bagger_arm":
        y, x = np.mgrid[0:a.shape[0], 0:a.shape[1]]
        gelenk = (x - 228) ** 2 + (y - 40) ** 2 <= 49
        weg = ((x > 196) & (y < 22)) | ((x > 212) & (y > 46)) | (x > 226)
        a[:, :, 3][weg & ~gelenk] = 0
    Image.fromarray(a.astype(np.uint8)).save(ZIEL / f"{name}.png")
