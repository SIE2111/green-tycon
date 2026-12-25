# Max' Wohnhaeuser bekommen eine rote Haustuer (Wunsch des Nutzers). Laeuft beim Freistellen mit.
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw
from PIL.PngImagePlugin import PngInfo

DIR = Path(__file__).resolve().parent.parent / "assets" / "gebaeude"

# Quelle, Ziel, Tuerflaeche in Bildpunkten. Jedes Haus gibt es zweimal: rot nur, solange dort Max' Buero ist (BuildingMap._buero_id).
TUEREN = [
    ("studentenbude_1", "studentenbude_rot_1", [(405.5, 481), (430.5, 468), (430.5, 538), (405.5, 551)]),
    ("maxhaus_1", "maxhaus_rot_1", [(308, 283), (318, 289), (323.5, 286), (335, 295), (335, 349), (308, 335)]),
    ("maxvilla_1", "maxvilla_rot_1", [(393, 330), (410, 326), (410, 355), (393, 365)]),
]


def faerbe(quelle: str, ziel: str, ecken: list) -> None:
    bild = Image.open(DIR / (quelle + ".png"))
    marke = PngInfo()   # Marke von uebergaenge.py behalten, sonst wird der Rand zweimal bearbeitet
    if "uebergang" in bild.info:
        marke.add_text("uebergang", "1")
    bild = bild.convert("RGBA")
    maske = Image.new("L", bild.size, 0)
    ImageDraw.Draw(maske).polygon(ecken, fill=255)
    hsv = np.array(bild.convert("RGB").convert("HSV"), dtype=np.float32)
    h, s, v = hsv[..., 0], hsv[..., 1], hsv[..., 2]
    holz = (np.array(maske) > 0) & (h >= 8) & (h <= 36) & (s > 45) & (v > 45)   # Holzfarben, keine Umrisse
    h[holz] = 2
    s[holz] = np.maximum(s[holz], 205)
    v[holz] = np.minimum(v[holz] * 1.18, 235)
    neu = Image.fromarray(hsv.astype(np.uint8), "HSV").convert("RGB").convert("RGBA")
    neu.putalpha(bild.getchannel("A"))
    aus = bild.copy()
    aus.paste(neu, (0, 0), Image.fromarray((holz * 255).astype(np.uint8)))
    aus.save(DIR / (ziel + ".png"), pnginfo=marke)


def main() -> None:
    for t in TUEREN:
        faerbe(*t)


if __name__ == "__main__":
    main()
