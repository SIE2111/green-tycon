"""Deko-Bogen, moderne Bruecke und Bahnschranke zuschneiden und freistellen.

assets/bogen_roh/bogen_D1.*      ->  assets/landschaft/<id>.png (20 Dinge, docs/deko_bogen.md)
                                     Nr. 13 ist ein Gebaeude: assets/gebaeude_roh/minirecycling_1.jpg
assets/bogen_roh/bruecke_1990.*  ->  assets/landschaft/bruecke_1990.png (nur die Fahrbahn, ohne Pfeiler und Wasser, halb so gross)
assets/bogen_roh/schranke.*      ->  assets/verkehr/schranke_pfosten.png (ohne Arm, den dreht das Spiel)

Aufruf (im Projektordner):  python tools/deko_schneiden.py
"""
import subprocess
import sys
import tempfile
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

import artikel_schneiden as artikel
import gebaeude_freistellen as frei

ROOT = artikel.ROOT
LAND = ROOT / "assets/landschaft"
IDS = ["bank", "liege", "gartentisch", "muelleimer", "blumenkuebel",
       "fahrradstaender", "laterne", "trinkbrunnen", "spielgeraet", "pergola",
       "vogelhaus", "beet", "minirecycling", "komposter", "wertstoffinsel",
       "regentonne", "beet_tulpen", "beet_rosen", "beet_wildblumen", "beet_sonnenblumen"]
BREITE = 384
for i in ["bank", "fahrradstaender", "spielgeraet", "pergola"]:   # Durchblicke
    frei.MIN_LOCH_JE_BILD[i + "_1"] = 60
frei.MIN_LOCH_JE_BILD.update({"liege_1": frei.NIE, "gartentisch_1": frei.NIE, "beet_sonnenblumen_1": 60})


def rand_weich(b):
    """Der Rasenrand laeuft weich aus, damit das Ding ohne Kante auf der Wiese steht."""
    a = np.asarray(b).astype(float)
    h, w = a.shape[:2]
    ys, xs = np.mgrid[0:h, 0:w]
    d = 1.0 - np.abs(xs - w / 2) / (w / 2) - np.abs(ys - (h - w / 4)) / (w / 4)   # 0 am Rand der Raute, 1 in der Mitte
    lind = np.abs(a[..., :3] - np.array([163, 199, 75])).sum(axis=2) < 75   # nur das helle Gras der Platte
    erde = (a[..., 0] > a[..., 2] + 10) & (ys > h - w / 4)                  # Rest der Erdkante vorne
    nah = np.abs(d) < 0.3
    a[..., 3] = np.where(lind & nah, a[..., 3] * np.clip(d / 0.22, 0, 1), a[..., 3])
    a[..., 3] = np.where(erde & (d < 0.06), 0, a[..., 3])
    dunkel = (a[..., 1] > a[..., 2] + 25) & (a[..., 1] >= a[..., 0]) & (np.abs(d) < 0.035)   # gruener Umriss der Platte
    a[..., 3] = np.where(dunkel, 0, a[..., 3])
    return Image.fromarray(a.astype("uint8"), "RGBA")


def deko():
    with tempfile.TemporaryDirectory() as t:
        artikel.schneide_raster(artikel.finde("bogen_D1"), 5, 4, IDS, Path(t))
        Image.open(Path(t) / "minirecycling_1.jpg").save(ROOT / "assets/gebaeude_roh/minirecycling_1.jpg", quality=95)
        rest = [i for i in IDS if i != "minirecycling"]
        for i in rest:
            b = frei.freistellen(Path(t) / f"{i}_1.jpg")
            b.resize((BREITE, round(b.height * BREITE / b.width)), Image.LANCZOS).save(LAND / f"{i}.png")
    subprocess.run([sys.executable, "tools/landschaft_flach.py", *rest], cwd=ROOT, check=True)
    for i in rest:
        rand_weich(Image.open(LAND / f"{i}.png").convert("RGBA")).save(LAND / f"{i}.png")


def ohne_zuschnitt(pfad):
    """Freistellen, aber in der Groesse der Vorlage (die Punkte unten sind dort abgelesen)."""
    b = Image.open(pfad).convert("RGB")
    ImageDraw.Draw(b).rectangle([0, 0, 1, 1], fill="black")
    ImageDraw.Draw(b).rectangle([b.width - 2, b.height - 2, b.width - 1, b.height - 1], fill="black")
    with tempfile.TemporaryDirectory() as t:
        b.save(Path(t) / "x.png")
        frei.MIN_LOCH_JE_BILD["x"] = 40
        return np.array(frei.freistellen(Path(t) / "x.png"))


def bruecke():
    a = ohne_zuschnitt(artikel.finde("bruecke_1990"))
    h, w = a.shape[:2]
    ys, xs = np.mgrid[0:h, 0:w]
    unter = ys > 768 + (xs - 253) * (380 - 768) / (925 - 253) + 3   # unter dem Traeger vorne
    a[unter, 3] = 0   # auch der Pfeiler: Er stuende im Spiel schief, weil das Bild auf die Kacheln verzerrt wird
    a[(xs < 253) & (ys > 625 + (xs - 79) * (742 - 625) / (253 - 79)), 3] = 0   # Stirnseite am Anfang
    a[:3, :3, 3] = 0
    a[-3:, -3:, 3] = 0
    Image.fromarray(a).resize((w // 2, h // 2), Image.LANCZOS).save(LAND / "bruecke_1990.png")


def schranke():
    a = ohne_zuschnitt(artikel.finde("schranke"))[:, :1300]
    h, w = a.shape[:2]
    ys, xs = np.mgrid[0:h, 0:w]
    arm = (xs < 850) & (ys < 822)
    hell = (a[..., :3].min(axis=2) > 175) & (xs > 750) & (xs < 822) & (ys < 885)
    a[arm | hell, 3] = 0
    # Ausschnitt: Fuss (870, 1236) steht unten in der Mitte
    b = Image.fromarray(a).crop((870 - 200, 460, 870 + 200, 1330))
    b.resize((b.width // 4, b.height // 4), Image.LANCZOS).save(ROOT / "assets/verkehr/schranke_pfosten.png")


if __name__ == "__main__":
    deko()
    bruecke()
    schranke()
