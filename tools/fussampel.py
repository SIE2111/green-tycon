# Macht aus den Bildern der Autoampel die kleine Ampel fuer Fussgaenger und Raeder (nur Rot und Gruen):
# das mittlere Licht wird schraeg herausgeschnitten, der obere Teil rutscht herunter.
# Nach neuen Autoampel-Bildern laufen lassen: python tools/fussampel.py
from PIL import Image, ImageDraw

ABSTAND = 55   # Pixel von Licht zu Licht
for aus, von in [("rot", "rot"), ("gruen", "gruen"), ("aus", "aus")]:
    bild = Image.open("assets/verkehr/ampel_%s.png" % von).convert("RGBA")
    b, h = bild.size
    oben = Image.new("L", (b, h), 0)
    ImageDraw.Draw(oben).polygon([(0, 0), (b, 0), (b, 90 - 0.25 * (b - 55)), (0, 90 + 0.25 * 55)], fill=255)
    neu = Image.new("RGBA", (b, h), (0, 0, 0, 0))
    unten = bild.copy()
    unten.paste((0, 0, 0, 0), (0, 0), oben.transform((b, h), Image.AFFINE, (1, 0, 0, 0, 1, -ABSTAND)))
    unten.paste((0, 0, 0, 0), (0, 0), oben)
    neu.alpha_composite(unten)
    kopf = Image.new("RGBA", (b, h), (0, 0, 0, 0))
    kopf.paste(bild, (0, 0), oben)
    neu.alpha_composite(kopf, (0, ABSTAND))
    neu.crop(neu.getbbox()).save("assets/verkehr/fussampel_%s.png" % aus)
