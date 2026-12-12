"""Viererbild teilen: Anlage + Bürogebäude + Person (oben) und Innenraum (unten) auf EINEM Bild (quadratisch).

Aufbau des Bildes (Quadrat):
  oben links  : die Anlage (isometrisch, weisser Hintergrund)
  oben mitte  : das kleine Buerogebaeude (isometrisch, 1x1, weisser Hintergrund)
  oben rechts : die Person (ganzer Koerper, weisser Hintergrund)
  unten       : der Innenraum (breit, ohne Person)
Das Buero wird links vorne an die Anlage gesetzt (ein gemeinsames Bild).

Ablage:  assets/dreier_roh/<id>.png (oder jpg/jpeg/webp)
Ergebnis:
  assets/gebaeude/<id>_1.png   Anlage mit Buero daneben (freigestellt)
  assets/npc_<id>.png          Person (freigestellt)
  assets/zimmer_<id>.png       Innenraum 1600x900

Aufruf (im Projektordner):  python tools/dreierbild_teilen.py
Passen die Schnitte nicht, die Zahlen unten anpassen.
"""
import sys
from pathlib import Path

from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
from gebaeude_freistellen import freistellen  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "assets" / "dreier_roh"
OBEN_ANTEIL = 0.42      # obere Zeile = 42 % der Bildhoehe
LINKS_ANTEIL = 0.44     # Anlage nimmt links 44 % der Breite
MITTE_ANTEIL = 0.67     # Buero reicht bis 67 % der Breite, danach kommt die Person
RAND = 0.01             # kleiner Sicherheitsrand an den Schnitten
TMP = ROOT / "assets" / "dreier_roh" / "_tmp"


def teile(pfad: Path) -> None:
    id_ = pfad.stem
    img = Image.open(pfad).convert("RGB")
    w, h = img.size
    ob = int(h * OBEN_ANTEIL)
    lx = int(w * LINKS_ANTEIL)
    r = int(min(w, h) * RAND)
    TMP.mkdir(exist_ok=True)

    mx = int(w * MITTE_ANTEIL)
    bau = img.crop((0, 0, lx - r, ob - r))
    buero = img.crop((lx + r, 0, mx - r, ob - r))
    mensch = img.crop((mx + r, 0, w, ob - r))
    raum = img.crop((0, ob + r, w, h))

    bau.save(TMP / "bau.png")
    mensch.save(TMP / "mensch.png")
    buero.save(TMP / "buero.png")
    anlage = freistellen(TMP / "bau.png")
    bu = freistellen(TMP / "buero.png")
    # Buero auf ca. 42 % der Anlagenbreite, links vorne an die Anlage setzen
    bw = int(anlage.width * 0.42)
    bu = bu.resize((bw, round(bu.height * bw / bu.width)), Image.LANCZOS)
    br = max(anlage.width, bw)
    leinwand = Image.new("RGBA", (br, max(anlage.height, bu.height)), (0, 0, 0, 0))
    leinwand.alpha_composite(anlage, (br - anlage.width, leinwand.height - anlage.height))
    leinwand.alpha_composite(bu, (0, leinwand.height - bu.height - int(anlage.height * 0.05)))
    leinwand.crop(leinwand.getbbox()).save(ROOT / "assets" / "gebaeude" / f"{id_}_1.png")
    freistellen(TMP / "mensch.png").save(ROOT / "assets" / f"npc_{id_}.png")

    # Raum auf 16:9 zuschneiden (Mitte) und auf 1600x900 bringen
    ziel = 16 / 9
    rw, rh = raum.size
    if rw / rh > ziel:
        neu_w = int(rh * ziel)
        x0 = (rw - neu_w) // 2
        raum = raum.crop((x0, 0, x0 + neu_w, rh))
    else:
        neu_h = int(rw / ziel)
        y0 = (rh - neu_h) // 2
        raum = raum.crop((0, y0, rw, y0 + neu_h))
    raum.resize((1600, 900), Image.LANCZOS).save(ROOT / "assets" / f"zimmer_{id_}.png")
    print(f"{id_}: Anlage mit Buero, Person und Zimmer gespeichert")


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
