"""Artikel-Bilder und die vier Gesichter von K.I. zuschneiden und freistellen.

assets/bogen_roh/bogen_A<nr>.*    ->  assets/items/<id>.png       (Plan: tools/artikelbogen.py)
assets/bogen_roh/ki_roboter.*     ->  assets/ki_roboter*.png      (Reihenfolge: docs/ki_roboter.md)

Aufruf (im Projektordner):  python tools/artikel_schneiden.py        alles, was noch fehlt
                            python tools/artikel_schneiden.py A1 ki  nur diese, vorhandene ersetzen
"""
import sys
import tempfile
from pathlib import Path

import numpy as np
from PIL import Image

import bogen_schneiden
import gebaeude_freistellen as frei
from artikelbogen import BOGEN

ROOT = Path(__file__).resolve().parent.parent
QUELLE = ROOT / "assets" / "bogen_roh"
KI = ["ki_roboter", "ki_roboter_neu", "ki_roboter_denkt", "ki_roboter_freut"]
GROESSE = 256
frei.MAX_BREITE = 10 ** 6   # erst hier verkleinern, sonst bekommen breite Bilder einen anderen Massstab
# weisse Luecken (z. B. unter Tischen) ab dieser Pixelzahl entfernen, siehe gebaeude_freistellen.py
frei.MIN_LOCH_JE_BILD.update({"windkanal_1": 400, "pruefstand_1": 150, "messgeraet_1": 150, "reinraum_1": frei.NIE})
# weisse Gegenstaende: innen nie etwas entfernen
for _i in ["dichtband", "oekostrom", "drohne", "luftsensor", "materialpass", "waermeplan", "stadtzwilling", "bim", "baumdrohnen", "gps", "carsharing", "bewegungsmelder",
           "brennwert", "dreifachglas", "led", "sparlampe", "energierouter", "smartmeter", "heimspeicher", "wallbox", "schnelllader", "festkoerper",
           "raumluft", "solarkocher", "nanosolar", "plastikenzym", "salzbatterie", "photosynthese", "perowskit", "autobus", "windrad", "thermostat",
           "solarrechner", "fckwfrei", "aplusfridge", "hybridbus", "dreiliter", "wechselrichter", "steckdose", "turbine8", "smarthome", "h2tank", "power2gas", "sortierkamera", "lithiumrecycling", "gearless", "rotorblatt", "co2app", "windfern",
           "saugroboter", "beetroboter", "haushelfer", "poolroboter", "naturpool"]:
    frei.MIN_LOCH_JE_BILD[_i + "_1"] = frei.NIE
# viele kleine Durchblicke: auch kleine Luecken entfernen
for _i in ["baugeruest", "klimabaeume", "moor", "fahrrad", "betonmischer", "ebagger", "regentonne", "dynamo"]:
    frei.MIN_LOCH_JE_BILD[_i + "_1"] = 120


# grosse Ideen (A24): weisses und Glas bleiben, unter dem Raddach die Luecken weg
for _i in ["spuelkasten", "daemmfenster", "parkautomat"]:
    frei.MIN_LOCH_JE_BILD[_i + "_1"] = frei.NIE
frei.MIN_LOCH_JE_BILD["radhaus_1"] = 200
# A25 bis A27 und A29: weisse Geraete und Glas bleiben, bei Raedern und Aesten auch kleine Luecken weg
for _i in ["kapselbahn", "spuelroboter"]:
    frei.MIN_LOCH_JE_BILD[_i + "_1"] = frei.NIE   # weisse Deckel sind keine Loecher
for _i in ["solarhalte", "pfandautomat", "duschwaerme", "ladelaterne", "carport", "radturm", "steckerspeicher", "akkutausch", "paketbox", "reihenpumpe", "luftsaeule", "kuehlhalte", "trinksaeule"]:
    frei.MIN_LOCH_JE_BILD[_i + "_1"] = frei.NIE
for _i in ["alurad", "nabendynamo", "pedelec", "radleih", "windbaum", "solarpumpe", "altplastikbank"]:
    frei.MIN_LOCH_JE_BILD[_i + "_1"] = 120
frei.MIN_LOCH_JE_BILD.update({"trinksaeule_1": 200, "reihenpumpe_1": 500, "steckerspeicher_1": 900})   # grosse Luecken (Kabelschlaufe, Rohr) durchsichtig

frei.MIN_LOCH_JE_BILD["russfilter_1"] = 900   # Luecken im Gestell, nicht der Glanz am Kessel


def schneide_raster(pfad, spalten, reihen, ids, ziel):
    """Jedes zusammenhaengende Teil gehoert zu dem Rasterfeld, in dem seine Mitte liegt.
    So bleiben lose Teile (Drohnen ueber den Setzlingen) beisammen und schmale Dinge gehen nicht verloren."""
    r = bogen_schneiden.RASTER
    bild = np.asarray(Image.open(pfad).convert("RGB"))
    hell = bild.min(axis=2).astype(int)
    motiv = (hell < 225) | (bild.max(axis=2).astype(int) - hell > 30)
    h, w = motiv.shape[0] // r, motiv.shape[1] // r
    klein = motiv[:h * r, :w * r].reshape(h, r, w, r).sum(axis=(1, 3)) >= 3
    feld = np.full((h, w), -1)
    for ys, xs in bogen_schneiden.teile_finden(klein):
        if len(ys) >= 4:
            y, x = (ys.min() + ys.max()) / 2, (xs.min() + xs.max()) / 2
            feld[ys, xs] = int(y * reihen / h) * spalten + int(x * spalten / w)
    for nr, name in enumerate(ids):
        m = np.pad(feld == nr, 1)
        if m.sum() < 400:
            raise ValueError(f"{pfad.name}: Feld {nr + 1} ({name}) ist leer")
        m = m[1:-1, 1:-1] | m[:-2, 1:-1] | m[2:, 1:-1] | m[1:-1, :-2] | m[1:-1, 2:]
        ys, xs = np.nonzero(m)
        y0, y1, x0, x1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
        aus = bild[y0 * r:y1 * r, x0 * r:x1 * r].copy()
        aus[~np.kron(m[y0:y1, x0:x1], np.ones((r, r), dtype=bool))] = 255
        rand = bogen_schneiden.RAND
        fertig = Image.new("RGB", (aus.shape[1] + 2 * rand, aus.shape[0] + 2 * rand), "white")
        fertig.paste(Image.fromarray(aus), (rand, rand))
        fertig.save(ziel / f"{name}_1.jpg", quality=95)


def teile(pfad, spalten, reihen, ids):
    """Schneidet den Bogen und stellt jedes Teil frei: {id: RGBA-Bild}"""
    with tempfile.TemporaryDirectory() as t:
        schneide_raster(pfad, spalten, reihen, ids, Path(t))
        return {i: frei.freistellen(Path(t) / f"{i}_1.jpg") for i in ids}


def finde(name):
    return next((p for p in sorted(QUELLE.glob(name + ".*")) if p.suffix.lower() in (".png", ".jpg", ".jpeg", ".webp")), None)


def kopf_mitte(bild):
    """Waagrechte Mitte des Kopfes = Mitte zwischen den orangen Ohren."""
    a = np.asarray(bild).astype(int)
    h = a.shape[0]
    orange = (a[:, :, 3] > 200) & (a[:, :, 0] > 170) & (a[:, :, 0] - a[:, :, 2] > 90) & (a[:, :, 0] - a[:, :, 1] > 50)
    xs = np.nonzero(orange[h // 4: int(h * 0.65)].sum(axis=0) > 5)[0]
    return (xs.min() + xs.max()) / 2


if __name__ == "__main__":
    nur = sys.argv[1:]
    for nr, (titel, sp, re_, art) in BOGEN.items():
        pfad, ids = finde(f"bogen_{nr}"), [a[0] for a in art]
        if pfad is None or (nur and nr not in nur) or (not nur and all((ROOT / f"assets/items/{i}.png").exists() for i in ids)):
            continue
        print(f"Bogen {nr}: {titel}")
        bilder = teile(pfad, sp, re_, ids)
        if "radhaus" in ids:   # das Glasdach (obere Haelfte) bleibt ganz, unten zwischen den Raedern sind die Luecken weg
            frei.MIN_LOCH_JE_BILD["radhaus_1"] = frei.NIE
            dach = teile(pfad, sp, re_, ids)["radhaus"]
            bilder["radhaus"].paste(dach.crop((0, 0, dach.width, dach.height // 2)), (0, 0))
            frei.MIN_LOCH_JE_BILD["radhaus_1"] = 200
        for i, b in bilder.items():
            b.thumbnail((GROESSE, GROESSE), Image.LANCZOS)
            b.save(ROOT / f"assets/items/{i}.png")
    pfad = finde("ki_roboter")
    if pfad and ("ki" in nur or (not nur and not (ROOT / "assets/ki_roboter_freut.png").exists())):
        print("K.I.")
        alle = teile(pfad, 2, 2, KI)
        # gleicher Ausschnitt fuer alle, damit der Kopf beim Wechsel des Gesichts nicht springt
        mitten = {i: kopf_mitte(b) for i, b in alle.items()}
        halb = max(max(mitten[i], b.width - mitten[i], b.height / 2) for i, b in alle.items())
        seite = int(np.ceil(halb * 2))
        for i, b in alle.items():
            q = Image.new("RGBA", (seite, seite), (0, 0, 0, 0))
            q.paste(b, (round(seite / 2 - mitten[i]), seite - b.height))
            q.resize((GROESSE, GROESSE), Image.LANCZOS).save(ROOT / f"assets/{i}.png")
