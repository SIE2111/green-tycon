"""Gebaeude-, Landschafts- und Boden-Bilder vorbereiten.

assets/gebaeude_roh/   -> assets/gebaeude/    (freistellen)
assets/landschaft_roh/ -> assets/landschaft/  (freistellen)
assets/boden_roh/      -> assets/boden/       (quadratisch zuschneiden, 512x512, kein Freistellen)

Freistellen: liest die Bilder (png, jpg, webp),
macht den weissen Hintergrund durchsichtig (nur die Flaeche, die vom Rand
her erreichbar ist - weisse Stellen IM Gebaeude bleiben erhalten),
schneidet auf das Grundstueck zu und speichert als PNG in assets/gebaeude/.

Aufruf (im Projektordner):  python tools/gebaeude_freistellen.py
"""
from collections import deque
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "assets" / "gebaeude_roh"
DST = ROOT / "assets" / "gebaeude"
MAX_BREITE = 768  # Zielbreite nach dem Zuschneiden (reicht fuer das Spiel)

BREITE_JE_BILD = {"fabrikwerk_1": 1280, "fabrikwerk_4": 1280}   # sehr grosse Gelaende

HELL = 232      # ab dieser Helligkeit zaehlt ein Pixel als Hintergrund
WEICH = 200     # zwischen WEICH und HELL: halb durchsichtiger Rand
MIN_LOCH = 1500 # eingeschlossene reinweisse Flaechen ab dieser Pixelzahl werden entfernt
# Bilder mit vielen kleinen Luecken (z. B. zwischen Baumkronen): kleinere Grenze.
# Nicht fuer Bilder mit weissen Teilen (Schnee, weisse Waende)!
NIE = 10 ** 9   # weisse Flaechen gehoeren zum Gebaeude (Dach, Tank)
MIN_LOCH_JE_BILD = {
    "punkthochhaus_1": 60, "ziegelhochhaus_1": 60, "solarhochhaus_1": NIE, "terrassenhaus_1": 60, "passivhochhaus_1": NIE, "zwillingsturm_1": 60, "sendeturm_1": NIE,
    "weingut_1": NIE, "brauerei_1": NIE, "hopfenfeld_1": 12, "weingarten_1": 12, "musikcafe_1": 25, "oekoclub_1": 25, "tanzlokal_1": 200,
    "wald": 40, "fischzucht_1": 40, "anlegestelle_1": 12, "grosskraftwerk_1": 150, "wuerstelbude_1": 60, "kohlekraftwerk_4": 150, "vergnuegungspark_1": 60, "dachrestaurant_1": 120, "konzertbuehne_1": 60, "h2tankstelle_1": NIE, "passivblock_1": NIE, "wohnblock_industrie_4": NIE, "h2stahl_1": NIE,
    "sbahn_1": 250, "erdwaerme_1": 600, "pellet_1": 90, "reparaturhaus_1": 250, "smartgrid_1": 90,
    "speicher_1": 900, "daemmung_1": 150, "windradfabrik_1": 300, "windpark_1": 250, "hoehenwind_1": 800, "waermespeicher_1": 150,
}
# Bilder mit Weiss am Rand des Motivs (Schnee auf dem Gipfel): Luecken in der Umrisslinie
# werden mit diesem Radius (Pixel) geschlossen, alles Weisse innerhalb des Umrisses bleibt.
UMRISS_SCHLIESSEN = {"berg": 12}


def freistellen(pfad: Path) -> Image.Image:
    img = Image.open(pfad).convert("RGBA")
    a = np.asarray(img).astype(np.int16)
    rgb = a[:, :, :3]
    hell = rgb.min(axis=2)                 # dunkelster Kanal
    bunt = rgb.max(axis=2) - rgb.min(axis=2)
    hinter = (hell >= HELL) & (bunt < 25)  # fast weiss, kaum Farbe
    rand = (hell >= WEICH) & (bunt < 35)

    h, w = hell.shape
    weg = np.zeros((h, w), dtype=bool)
    q = deque()
    for x in range(w):
        for y in (0, h - 1):
            if rand[y, x] and not weg[y, x]:
                weg[y, x] = True
                q.append((y, x))
    for y in range(h):
        for x in (0, w - 1):
            if rand[y, x] and not weg[y, x]:
                weg[y, x] = True
                q.append((y, x))
    while q:
        y, x = q.popleft()
        for ny, nx in ((y - 1, x), (y + 1, x), (y, x - 1), (y, x + 1)):
            if 0 <= ny < h and 0 <= nx < w and not weg[ny, nx] and rand[ny, nx]:
                weg[ny, nx] = True
                q.append((ny, nx))

    # Eingeschlossene weisse Flaechen (z. B. Hintergrund hinter einem Geruest):
    # nur wenn sie gross und fast reinweiss sind, sonst gehoeren sie zum Gebaeude.
    rein = (hell >= 242) & (bunt < 12) & ~weg
    besucht = np.zeros((h, w), dtype=bool)
    for sy, sx in zip(*np.nonzero(rein)):
        if besucht[sy, sx]:
            continue
        gruppe = [(sy, sx)]
        besucht[sy, sx] = True
        i = 0
        while i < len(gruppe):
            y, x = gruppe[i]
            i += 1
            for ny, nx in ((y - 1, x), (y + 1, x), (y, x - 1), (y, x + 1)):
                if 0 <= ny < h and 0 <= nx < w and rein[ny, nx] and not besucht[ny, nx]:
                    besucht[ny, nx] = True
                    gruppe.append((ny, nx))
        if len(gruppe) >= MIN_LOCH_JE_BILD.get(pfad.stem, MIN_LOCH):
            ys, xs = zip(*gruppe)
            weg[list(ys), list(xs)] = True

    r = UMRISS_SCHLIESSEN.get(pfad.stem, 0)
    if r > 0:
        weg = _umriss_schuetzen(weg, r)

    alpha = np.full((h, w), 255, dtype=np.int16)
    alpha[weg & hinter] = 0
    # weicher Uebergang am Rand
    weich = weg & ~hinter
    t = (hell[weich] - WEICH) / float(HELL - WEICH)
    alpha[weich] = (255 * (1.0 - np.clip(t, 0, 1))).astype(np.int16)

    out = a.copy()
    out[:, :, 3] = alpha
    res = Image.fromarray(out.astype(np.uint8), "RGBA")
    box = res.getchannel("A").point(lambda v: 255 if v > 40 else 0).getbbox()
    if box:
        res = res.crop(box)
    if res.width > BREITE_JE_BILD.get(pfad.stem, MAX_BREITE):
        res = res.resize((BREITE_JE_BILD.get(pfad.stem, MAX_BREITE), round(res.height * BREITE_JE_BILD.get(pfad.stem, MAX_BREITE) / res.width)), Image.LANCZOS)
    return res


def _umriss_schuetzen(weg: np.ndarray, r: int) -> np.ndarray:
    """Schliesst Luecken im Umriss (Dilatation + Erosion) und gibt nur den Hintergrund
    ausserhalb des geschlossenen Umrisses frei."""
    from PIL import ImageFilter
    motiv = Image.fromarray(((~weg) * 255).astype(np.uint8), "L")
    groesse = 2 * r + 1
    zu = motiv.filter(ImageFilter.MaxFilter(groesse)).filter(ImageFilter.MinFilter(groesse))
    innen = np.asarray(zu) > 0
    # Aussenbereich: vom Bildrand aus ueber Pixel, die nicht im geschlossenen Motiv liegen
    h, w = weg.shape
    aussen = np.zeros((h, w), dtype=bool)
    q = deque()
    for x in range(w):
        for y in (0, h - 1):
            if not innen[y, x] and not aussen[y, x]:
                aussen[y, x] = True
                q.append((y, x))
    for y in range(h):
        for x in (0, w - 1):
            if not innen[y, x] and not aussen[y, x]:
                aussen[y, x] = True
                q.append((y, x))
    while q:
        y, x = q.popleft()
        for ny, nx in ((y - 1, x), (y + 1, x), (y, x - 1), (y, x + 1)):
            if 0 <= ny < h and 0 <= nx < w and not aussen[ny, nx] and not innen[ny, nx]:
                aussen[ny, nx] = True
                q.append((ny, nx))
    return weg & aussen


TEXTUR_GROESSE = 512  # Boden-Texturen (von oben gesehen) werden nur verkleinert


def textur(pfad: Path) -> Image.Image:
    img = Image.open(pfad).convert("RGB")
    seite = min(img.width, img.height)
    links = (img.width - seite) // 2
    oben = (img.height - seite) // 2
    img = img.crop((links, oben, links + seite, oben + seite))
    return img.resize((TEXTUR_GROESSE, TEXTUR_GROESSE), Image.LANCZOS)


def bearbeite(quelle: Path, ziel_ordner: Path, funktion) -> None:
    if not quelle.exists():
        return
    ziel_ordner.mkdir(parents=True, exist_ok=True)
    for p in sorted(quelle.iterdir()):
        if p.suffix.lower() not in (".png", ".jpg", ".jpeg", ".webp"):
            continue
        ziel = ziel_ordner / (p.stem + ".png")
        if ziel.exists() and ziel.stat().st_mtime >= p.stat().st_mtime:
            continue  # schon erledigt
        bild = funktion(p)
        bild.save(ziel)
        print(f"{p.name} -> {ziel.relative_to(ROOT)}  ({bild.width}x{bild.height})")


def main() -> None:
    assets = ROOT / "assets"
    bearbeite(SRC, DST, freistellen)
    bearbeite(assets / "landschaft_roh", assets / "landschaft", freistellen)
    bearbeite(assets / "boden_roh", assets / "boden", textur)
    import rote_tuer
    rote_tuer.main()
    import uebergaenge   # Platte weg, Raender weich
    uebergaenge.main()
    import vorschau_bilder
    vorschau_bilder.main()
    print("Fertig.")


if __name__ == "__main__":
    main()
