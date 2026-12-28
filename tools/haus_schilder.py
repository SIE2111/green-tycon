"""Rote Tafel "KRANKENHAUS" an die drei Krankenhaus-Bilder (Wunsch des Nutzers 28.12.2026). Kein rotes Kreuz: Das ist
gesetzlich geschuetzt. Laeuft je Bild nur einmal (Merker "schild" im PNG); nach einem neuen Bild die Punkte neu ablesen,
danach tools/vorschau_bilder.py laufen lassen."""
import os
from PIL import Image, ImageDraw, ImageFont
from PIL.PngImagePlugin import PngInfo
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
# Text, unten links, unten rechts, Hoehe, Laenge der Pfosten (0 = steht auf der Dachkante)
SCHILD = {
    "krankenhaus_1": ("KRANKENHAUS", (278, 205), (558, 93), 46, 0),
    "krankenhaus_2000_1": ("KRANKENHAUS", (278, 192), (558, 82), 46, 0),
    "krankenhaus_2020_1": ("KRANKENHAUS", (462, 528), (702, 398), 42, 18),
}
ROT, RAND = (184, 34, 38, 255), (70, 16, 18, 255)
for name, (text, ul, ur, h, pfosten) in SCHILD.items():
    pfad = "assets/gebaeude/%s.png" % name
    bild = Image.open(pfad)
    info = {k: v for k, v in bild.info.items() if isinstance(v, str)}
    if "schild" in info:
        continue
    b = bild.convert("RGBA")
    B, H = b.width * 3, b.height * 3
    steil = (ur[1] - ul[1]) / (ur[0] - ul[0])
    ebene = Image.new("RGBA", (B, H))
    d = ImageDraw.Draw(ebene)
    for t in (0.12, 0.88) if pfosten else (0.08, 0.36, 0.64, 0.92):
        x = (ul[0] + (ur[0] - ul[0]) * t) * 3
        y = (ul[1] + (ur[1] - ul[1]) * t) * 3
        d.rectangle([x - 6, y - 10, x + 6, y + (pfosten or 5) * 3], fill=(66, 62, 60, 255))
    lang = int(((ur[0] - ul[0]) ** 2 + (ur[1] - ul[1]) ** 2) ** 0.5) * 3
    tafel = Image.new("RGBA", (lang, h * 3), ROT)
    t = ImageDraw.Draw(tafel)
    t.rectangle([0, 0, lang - 1, h * 3 - 1], outline=RAND, width=6)
    g = 40
    while t.textlength(text, font=ImageFont.truetype("C:/Windows/Fonts/arialbd.ttf", g + 2)) < lang - 50 and g < h * 3 * 0.86:
        g += 2
    t.text((lang / 2, h * 1.5), text, font=ImageFont.truetype("C:/Windows/Fonts/arialbd.ttf", g), fill=(255, 250, 240, 255), anchor="mm")
    # Parallelogramm: x bleibt, y folgt der Kante
    x0, y0, breit = ul[0] * 3, (ul[1] - h) * 3, (ur[0] - ul[0]) * 3
    ebene.alpha_composite(tafel.transform((B, H), Image.AFFINE, (lang / breit, 0, -x0 * lang / breit, -steil, 1, x0 * steil - y0), Image.BICUBIC))
    b.alpha_composite(ebene.resize(b.size, Image.LANCZOS))
    m = PngInfo()
    for k, v in info.items():
        m.add_text(k, v)
    m.add_text("schild", "1")
    b.save(pfad, pnginfo=m)
    print(name)
