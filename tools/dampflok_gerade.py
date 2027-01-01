# Dampflok genau von vorne und von hinten (fuer Gleise, die am Schirm senkrecht laufen), gezeichnet passend zum gemalten
# Bild zug_dampflok_v. Ersetzt Bogen V22, bis es ihn gibt. Aufruf: python tools/dampflok_gerade.py
import math, random
from pathlib import Path
from PIL import Image, ImageDraw

Z = Path(__file__).resolve().parent.parent / "assets/verkehr"
B, H, F = 324, 240, 6               # Bildgroesse und Vergroesserung beim Zeichnen
CX, GY = B / 2, H - B / 4 + 12      # Mitte der Lok am Boden
RAND = (24, 25, 27, 255)
GRUEN, GRUEN_H, GRUEN_D = (62, 103, 72), (84, 128, 92), (44, 76, 53)
GRAU, GRAU_H, GRAU_D = (74, 74, 79), (112, 112, 118), (46, 46, 50)
ROT, ROT_D = (190, 56, 46), (138, 38, 32)
GOLD, GOLD_H, GOLD_D = (196, 146, 70), (236, 196, 120), (140, 98, 40)


def lok(vorn):
    im = Image.new("RGBA", (B * F, H * F), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    lang = 85.0

    def p(x, l, h):   # x quer, l laengs ab der Stirn (0) nach hinten, h Hoehe; hinten gesehen laeuft l umgekehrt
        tief = (lang - l) if vorn else (l - lang)
        return ((CX + x * 1.36) * F, (GY + tief * 0.68 - h) * F)

    def viel(pt, farbe, dick=1.5):
        d.polygon(pt, fill=farbe)
        d.line(pt + [pt[0], pt[1]], fill=RAND, width=round(dick * F), joint="curve")

    def kasten(x0, x1, l0, l1, h0, h1, oben, stirn):
        nah, fern = (l0, l1) if vorn else (l1, l0)
        viel([p(x0, fern, h1), p(x1, fern, h1), p(x1, nah, h1), p(x0, nah, h1)], oben)
        viel([p(x0, nah, h1), p(x1, nah, h1), p(x1, nah, h0), p(x0, nah, h0)], stirn)
        return nah

    def rund(x, l, h, r, farbe, dick=1.5, ry=None):
        mx, my = p(x, l, h)
        rx, ry = r * 1.36 * F, (ry or r * 1.25) * F
        d.ellipse([mx - rx, my - ry, mx + rx, my + ry], fill=farbe, outline=RAND, width=round(dick * F))

    def rohr(r, l0, l1, h):   # liegender Kessel
        nah, fern = (l0, l1) if vorn else (l1, l0)
        bogen = [(math.cos(a) * r, math.sin(a) * r) for a in [math.pi * i / 24 for i in range(25)]]
        pt = [p(x, fern, h + y) for x, y in bogen] + [p(x, nah, h + y) for x, y in reversed(bogen)]
        viel(pt, GRAU)
        for s, e, f in [(0.30, 0.62, GRAU_H), (-0.98, -0.55, GRAU_D)]:
            hs, he = math.sqrt(1 - s * s) * r, math.sqrt(1 - e * e) * r
            d.polygon([p(s * r, fern, h + hs), p(e * r, fern, h + he), p(e * r, nah, h + he), p(s * r, nah, h + hs)], fill=f)
        for l in (36, 58, 82):
            d.line([p(x, l, h + y) for x, y in bogen], fill=GOLD, width=round(1.3 * F))

    def stehend(l, h0, h1, r0, r1, farbe, hell, kappe):
        a, b = p(0, l, h0), p(0, l, h1)
        viel([(a[0] - r0 * F, a[1]), (b[0] - r1 * F, b[1]), (b[0] + r1 * F, b[1]), (a[0] + r0 * F, a[1])], farbe)
        d.polygon([(a[0] - r0 * .55 * F, a[1] - F), (b[0] - r1 * .55 * F, b[1]), (b[0] - r1 * .1 * F, b[1]), (a[0] - r0 * .1 * F, a[1] - F)], fill=hell)
        d.ellipse([b[0] - r1 * 1.15 * F, b[1] - r1 * .62 * F, b[0] + r1 * 1.15 * F, b[1] + r1 * .62 * F], fill=kappe, outline=RAND, width=round(1.3 * F))

    def kuppel():
        a = p(0, 66, 57)
        pt = [(a[0] - 9 * F, a[1] + 2 * F)] + [(a[0] - math.cos(w) * 8 * F, a[1] - 11 * F - math.sin(w) * 9 * F) for w in [math.pi * i / 16 for i in range(17)]] + [(a[0] + 9 * F, a[1] + 2 * F)]
        viel(pt, GOLD)
        d.ellipse([a[0] - 5 * F, a[1] - 17 * F, a[0] - F, a[1] - 3 * F], fill=GOLD_H)

    def schlot():
        stehend(20, 57, 84, 6.5, 6.0, GRAU, GRAU_H, GRAU_H)
        b = p(0, 20, 84)
        d.ellipse([b[0] - 4.5 * F, b[1] - 2.4 * F, b[0] + 4.5 * F, b[1] + 2.4 * F], fill=(22, 22, 24))

    def raeder():
        for l in ((120, 80, 40, 4) if vorn else (40, 80, 120, 166)):
            for s in (-1, 1):
                x, y = p(s * 15, l, 0)
                d.rounded_rectangle([x - 4 * F, y - 17 * F, x + 4 * F, y], 2 * F, fill=ROT_D, outline=RAND, width=F)

    def haus():
        l0, l1 = 112, 150
        nah = l0 if vorn else l1
        fern = l1 if vorn else l0
        viel([p(-23, nah, 24)] + [p(-23 * math.cos(math.pi * i / 20), nah, 70 + 11 * math.sin(math.pi * i / 20)) for i in range(21)] + [p(23, nah, 24)], GRUEN)
        for s in (-1, 1):
            rund(s * 13, nah, 61, 4.6, GOLD, 1.2)
            rund(s * 13, nah, 61, 3.2, (150, 168, 178), 0.8)
        bogen = [(25 * math.cos(a), 70 + 12 * math.sin(a)) for a in [math.pi * i / 24 for i in range(25)]]
        v = 3 if vorn else -3
        viel([p(x, fern + v, y) for x, y in bogen] + [p(x, nah - v, y) for x, y in reversed(bogen)], GRAU)
        d.polygon([p(3, fern + v, 81.5), p(12, fern + v, 80), p(12, nah - v, 80), p(3, nah - v, 81.5)], fill=GRAU_H)
        d.line([p(x, (l0 + l1) / 2, y) for x, y in bogen], fill=GRAU_D, width=F)
        d.line([p(x, nah - v, y) for x, y in bogen], fill=RAND, width=round(2.4 * F), joint="curve")

    def tanks():
        for s in (-1, 1):
            x0, x1 = sorted((s * 13, s * 23))
            nah = kasten(x0, x1, 52, 112, 24, 50, GRUEN_H, GRUEN)
            if vorn:
                d.line([p(x0 + 1.5, nah, 47), p(x1 - 1.5, nah, 47), p(x1 - 1.5, nah, 27), p(x0 + 1.5, nah, 27), p(x0 + 1.5, nah, 47)], fill=GOLD, width=F)
            mx, my = p(s * 18, 66, 51)
            d.ellipse([mx - 4 * F, my - 2.4 * F, mx + 4 * F, my + 2.4 * F], fill=GRUEN_D, outline=RAND, width=F)

    def bohle(l):
        viel([p(-25, l, 24), p(25, l, 24), p(25, l, 13), p(-25, l, 13)], ROT)
        d.line([p(-23, l, 14.6), p(23, l, 14.6)], fill=ROT_D, width=2 * F)
        x, y = p(0, l, 17)   # Kupplung
        d.line([(x, y - 2 * F), (x, y + 8 * F)], fill=RAND, width=2 * F)
        d.ellipse([x - 3 * F, y + 5 * F, x + 3 * F, y + 12 * F], outline=RAND, width=round(1.6 * F))
        for s in (-1, 1):
            rund(s * 16, l, 18, 5.0, GRAU_D)
            rund(s * 16, l, 18, 3.4, GRAU_H, 0.6)

    def laternen(l, h):
        for s in (-1, 1):
            x, y = p(s * 18, l, h)
            d.rectangle([x - 2 * F, y - 8 * F, x + 2 * F, y - 4 * F], fill=GRAU_D, outline=RAND, width=F)
            rund(s * 18, l, h, 4.0, GRAU_D, 1.2)
            rund(s * 18, l, h, 2.7, (250, 226, 160), 0.6)

    raeder()
    if vorn:
        kasten(-22, 22, 150, 170, 24, 52, GRAU_D, GRUEN)
        haus()
        kasten(-25, 25, 0, 112, 20, 24, GRAU, GRAU_D)
        rohr(14.5, 12, 112, 43)
        tanks()
        rohr(14.5, 12, 54, 43)
        kuppel()
        schlot()
        for s in (-1, 1):
            viel([p(s * 9, 14, 34), p(s * 15, 14, 24), p(s * 6, 14, 24)], GRAU_D)
        rund(0, 12, 43, 14.5, GRAU_D)
        rund(0, 12, 43, 11.5, GRAU, 1.0)
        rund(0, 12, 43, 2.4, GRAU_H, 0.8)
        x, y = p(0, 12, 43)
        d.line([(x, y), (x + 9 * F, y - 4 * F)], fill=GRAU_H, width=round(1.4 * F))
        d.arc([x - 13 * F, y - 12 * F, x + 5 * F, y + 6 * F], 185, 265, fill=GRAU_H, width=round(1.4 * F))
        bohle(0)
        laternen(2, 30)
    else:
        kasten(-25, 25, 0, 112, 20, 24, GRAU, GRAU_D)
        rohr(14.5, 12, 112, 43)
        schlot()
        kuppel()
        tanks()
        haus()
        nah = kasten(-22, 22, 150, 170, 24, 52, GRAU_D, GRUEN)
        rnd = random.Random(3)
        for i in range(70):   # Kohle
            x, y = p(rnd.uniform(-18, 18), rnd.uniform(153, 167), 52 + rnd.uniform(0, 3))
            r = rnd.uniform(1.6, 3.0) * F
            g = rnd.choice((34, 44, 58))
            d.ellipse([x - r, y - r * .8, x + r, y + r * .8], fill=(g, g, g + 3), outline=(20, 20, 22), width=round(.5 * F))
        d.line([p(-19, nah, 47), p(19, nah, 47), p(19, nah, 28), p(-19, nah, 28), p(-19, nah, 47)], fill=GOLD, width=F)
        bohle(nah)
        laternen(nah, 35)
    return im.resize((B, H), Image.LANCZOS)


if __name__ == "__main__":
    for name, vorn in (("vorn", True), ("hinten", False)):
        lok(vorn).save(Z / f"zug_dampflok_{name}.png")
        y = GY + (65 if vorn else -65) * 0.68 - 84
        print("zug_dampflok_" + name, "Schlot fuer ZugBild.GANZ:", round(CX), round(y))
