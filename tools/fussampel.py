# Macht aus den Bildern der Autoampel die kleine Ampel fuer Fussgaenger und Raeder (nur Rot und Gruen):
# das mittlere Licht wird schraeg herausgeschnitten, der obere Teil rutscht herunter.
# Nach neuen Autoampel-Bildern laufen lassen: python tools/fussampel.py
from PIL import Image, ImageDraw

ABSTAND = 55   # Pixel von Licht zu Licht
# Schwarzes Glas mit Maennchen: oben steht es, unten geht es
def maennchen(bild, mitte, geht, farbe):
    m = 8
    g = Image.new("RGBA", (40 * m, 44 * m), (0, 0, 0, 0))
    d = ImageDraw.Draw(g)
    d.ellipse([2 * m, 2 * m, 38 * m, 42 * m], fill=(18, 18, 20, 255))
    f = farbe + (255,)
    def strich(punkte, dick):
        d.line([(x * m, y * m) for x, y in punkte], fill=f, width=int(dick * m), joint="curve")
        for x, y in (punkte[0], punkte[-1]):
            d.ellipse([(x - dick / 2) * m, (y - dick / 2) * m, (x + dick / 2) * m, (y + dick / 2) * m], fill=f)
    d.ellipse([16 * m, 6 * m, 24 * m, 14 * m], fill=f)
    if geht:
        strich([(20, 17), (18, 27)], 7)
        strich([(18, 27), (25, 31), (28, 38)], 4.5)
        strich([(18, 27), (15, 33), (10, 37)], 4.5)
        strich([(20, 17), (26, 23), (31, 24)], 3.5)
        strich([(20, 17), (14, 21), (12, 27)], 3.5)
    else:
        strich([(20, 18), (20, 27)], 8)
        strich([(17.5, 27), (17.5, 38)], 4.5)
        strich([(22.5, 27), (22.5, 38)], 4.5)
        strich([(14, 18), (13.5, 28)], 3.5)
        strich([(26, 18), (26.5, 28)], 3.5)
    g = g.resize((36, 40), Image.LANCZOS)
    bild.alpha_composite(g, (mitte[0] - 18, mitte[1] - 20))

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
    maennchen(neu, (59, 123), False, (255, 70, 50) if aus == "rot" else (95, 35, 30))
    maennchen(neu, (59, 178), True, (90, 255, 110) if aus == "gruen" else (30, 75, 40))
    neu.crop(neu.getbbox()).save("assets/verkehr/fussampel_%s.png" % aus)
