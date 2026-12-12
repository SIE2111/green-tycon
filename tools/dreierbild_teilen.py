"""Dreierbild/Viererbild teilen: Anlage (+ Buerogebaeude) + Person (oben) und Innenraum (unten) auf EINEM Bild.

Das Bild ist quadratisch mit weissem Hintergrund und weissen Luecken zwischen den Teilen:
  oben   : 2 oder 3 Teile nebeneinander
           3 Teile = Anlage | Buerogebaeude | Person   (Buero wird links vorne an die Anlage gesetzt)
           2 Teile = Anlage mit Buero auf einem Grundstueck | Person
  unten  : der Innenraum (breit, ohne Person)
Die Schnitte werden automatisch an den weissen Luecken gesucht.

Ablage:  assets/dreier_roh/<id>.png (oder jpg/jpeg/webp)
Ergebnis:
  assets/gebaeude/<id>_1.png   Anlage (mit Buero), freigestellt
  assets/npc_<id>.png          Person, freigestellt
  assets/zimmer_<id>.png       Innenraum 1600x900

Aufruf (im Projektordner):  python tools/dreierbild_teilen.py
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
from gebaeude_freistellen import freistellen  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "assets" / "dreier_roh"
TMP = SRC / "_tmp"
WEISS = 235  # ab dieser Helligkeit zaehlt ein Pixel als weiss


def luecken(inhalt: np.ndarray, min_laenge: int) -> list:
    """Liefert (start, ende) aller Folgen ohne Inhalt, die mindestens min_laenge lang sind."""
    res = []
    start = None
    for i, v in enumerate(inhalt):
        if not v and start is None:
            start = i
        if v and start is not None:
            if i - start >= min_laenge:
                res.append((start, i))
            start = None
    if start is not None and len(inhalt) - start >= min_laenge:
        res.append((start, len(inhalt)))
    return res


def teile(pfad: Path) -> None:
    id_ = pfad.stem
    img = Image.open(pfad).convert("RGB")
    w, h = img.size
    mask = np.asarray(img).min(axis=2) < WEISS   # True = Inhalt
    # 1) Trennlinie zwischen oberer Zeile und Innenraum: groesste weisse Zeilenfolge zwischen 30 % und 70 % der Hoehe
    zeilen = mask.sum(axis=1) > w * 0.003
    gl = [g for g in luecken(zeilen, int(h * 0.01)) if g[0] > h * 0.30 and g[1] < h * 0.75]
    if gl:
        g = max(gl, key=lambda x: x[1] - x[0])
        ob = (g[0] + g[1]) // 2
    else:
        ob = int(h * 0.48)
    oben = mask[:ob]
    # 2) Spalten-Luecken in der oberen Zeile: die zwei groessten trennen 3 Teile (sonst die groesste = 2 Teile)
    spalten = oben.sum(axis=0) > 2
    gs = [g for g in luecken(spalten, int(w * 0.004)) if g[0] > w * 0.15 and g[1] < w * 0.95]
    gs.sort(key=lambda x: x[1] - x[0], reverse=True)
    schnitte = sorted(((g[0] + g[1]) // 2) for g in gs[:2])
    TMP.mkdir(exist_ok=True)

    if len(schnitte) >= 2 and (schnitte[1] - schnitte[0]) > w * 0.08:
        teile_x = [(0, schnitte[0]), (schnitte[0], schnitte[1]), (schnitte[1], w)]
    else:
        s = schnitte[0] if schnitte else int(w * 0.6)
        teile_x = [(0, s), (s, w)]
    stuecke = []
    for i, (a, b) in enumerate(teile_x):
        p = TMP / f"t{i}.png"
        img.crop((a, 0, b, ob)).save(p)
        stuecke.append(freistellen(p))

    anlage = stuecke[0]
    if len(stuecke) == 3:
        bu = stuecke[1]
        bw = int(anlage.width * 0.42)
        bu = bu.resize((bw, round(bu.height * bw / bu.width)), Image.LANCZOS)
        br = max(anlage.width, bw)
        lw = Image.new("RGBA", (br, max(anlage.height, bu.height)), (0, 0, 0, 0))
        lw.alpha_composite(anlage, (br - anlage.width, lw.height - anlage.height))
        lw.alpha_composite(bu, (0, lw.height - bu.height - int(anlage.height * 0.05)))
        anlage = lw.crop(lw.getbbox())
    mensch = stuecke[-1]
    anlage.save(ROOT / "assets" / "gebaeude" / f"{id_}_1.png")
    mensch.save(ROOT / "assets" / f"npc_{id_}.png")

    # Innenraum: untere Zone, Rahmen/Weiss ausserhalb weglassen, auf 16:9 bringen
    raum = img.crop((0, ob, w, h))
    rm = mask[ob:]
    ys, xs = np.nonzero(rm)
    if len(xs):
        raum = raum.crop((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1))
    rw, rh = raum.size
    ziel = 16 / 9
    if rw / rh > ziel:
        nw = int(rh * ziel)
        x0 = (rw - nw) // 2
        raum = raum.crop((x0, 0, x0 + nw, rh))
    else:
        nh = int(rw / ziel)
        y0 = (rh - nh) // 2
        raum = raum.crop((0, y0, rw, y0 + nh))
    raum.resize((1600, 900), Image.LANCZOS).save(ROOT / "assets" / f"zimmer_{id_}.png")
    print(f"{id_}: {len(teile_x)} Teile oben (Schnitte bei {schnitte}, Zeile {ob}), Zimmer und Figur gespeichert")


def main() -> None:
    SRC.mkdir(parents=True, exist_ok=True)
    (ROOT / "assets" / "gebaeude").mkdir(exist_ok=True)
    dateien = [p for p in SRC.iterdir() if p.suffix.lower() in (".png", ".jpg", ".jpeg", ".webp")]
    if not dateien:
        print("Keine Bilder in assets/dreier_roh/")
    for p in dateien:
        teile(p)
    for f in TMP.glob("*.png"):
        f.unlink()
    if TMP.exists():
        TMP.rmdir()


if __name__ == "__main__":
    main()
