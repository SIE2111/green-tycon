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
from PIL import Image, ImageFilter

sys.path.insert(0, str(Path(__file__).resolve().parent))
from gebaeude_freistellen import freistellen  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "assets" / "dreier_roh"
TMP = SRC / "_tmp"
WEISS = 246  # ab dieser Helligkeit zaehlt ein Pixel als weiss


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
    innen = pfad.stem.startswith("innen_")   # nur Person und Raum, das Gebaeude gibt es schon (docs/hallen_innen_bogen.md)
    id_ = pfad.stem.removeprefix("innen_")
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
    TMP.mkdir(exist_ok=True)
    # 2) Teile der oberen Zeile = zusammenhaengende Inhalts-Flaechen (leicht aufgeblaeht), von links nach rechts
    f = 8
    klein = Image.fromarray((mask[:ob] * 255).astype(np.uint8)).resize((w // f, ob // f), Image.BOX)
    klein = klein.point(lambda v: 255 if v > 20 else 0).filter(ImageFilter.MaxFilter(5))
    km = np.asarray(klein) > 0
    lab = np.zeros(km.shape, dtype=np.int32)
    n = 0
    for sy, sx in zip(*np.nonzero(km)):
        if lab[sy, sx]:
            continue
        n += 1
        q = [(sy, sx)]
        lab[sy, sx] = n
        while q:
            y, x = q.pop()
            for ny, nx in ((y - 1, x), (y + 1, x), (y, x - 1), (y, x + 1)):
                if 0 <= ny < km.shape[0] and 0 <= nx < km.shape[1] and km[ny, nx] and not lab[ny, nx]:
                    lab[ny, nx] = n
                    q.append((ny, nx))
    gruppen = []
    for k in range(1, n + 1):
        ys, xs = np.nonzero(lab == k)
        if len(xs) > km.size * 0.004:
            gruppen.append((int(xs.min()), k))
    gruppen.sort()
    ganz = np.asarray(img).copy()
    stuecke = []
    teile_x = []
    for i, (_, k) in enumerate(gruppen):
        flaeche = np.kron(lab == k, np.ones((f, f), dtype=bool))
        flaeche = np.pad(flaeche, ((0, max(0, ob - flaeche.shape[0])), (0, max(0, w - flaeche.shape[1]))))[:ob, :w]
        flaeche = np.asarray(Image.fromarray((flaeche * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(2 * f + 1))) > 0
        teil = ganz[:ob].copy()
        teil[~flaeche] = 255
        ys, xs = np.nonzero(flaeche)
        pfad_t = TMP / f"t{i}.png"
        Image.fromarray(teil).crop((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1)).save(pfad_t)
        stuecke.append(freistellen(pfad_t))
        teile_x.append((int(xs.min()), int(xs.max())))
    schnitte = [t[0] for t in teile_x]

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
    if not innen:
        anlage.save(ROOT / "assets" / "gebaeude" / f"{id_}_1.png")
    mensch.save(ROOT / "assets" / f"npc_{id_}.png")

    # Innenraum: untere Zone, Rahmen/Weiss ausserhalb weglassen, auf 16:9 bringen
    raum = img.crop((0, ob, w, h))
    rm = mask[ob:]
    ys, xs = np.nonzero(rm)
    if len(xs):
        raum = raum.crop((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1))
    if innen:   # schwarzer Rahmen weg
        raum = raum.crop((8, 8, raum.width - 8, raum.height - 8))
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
    nur = sys.argv[1:]   # optional: nur diese Ids bearbeiten, z. B. python tools/dreierbild_teilen.py wind
    for p in dateien:
        if nur and p.stem not in nur:
            continue
        teile(p)
    for f in TMP.glob("*.png"):
        f.unlink()
    if TMP.exists():
        TMP.rmdir()


if __name__ == "__main__":
    main()
