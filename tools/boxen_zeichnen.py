# Zeichnet die kleinen Aufsteller (Boxen, Container, Windpumpe) als isometrische Bilder nach
# assets/landschaft/box_<id>.png. 768 px = 1 Kachel breit, untere Bildkante = vordere Kachelecke.
# Aufruf: python tools/boxen_zeichnen.py      Eigene Bilder einfach unter gleichem Namen ablegen.
import math
import random
from pathlib import Path
from PIL import Image, ImageDraw

ZIEL = Path(__file__).resolve().parent.parent / "assets" / "landschaft"
B, H, S = 768, 860, 2          # Breite, Hoehe, Ueberabtastung
TINTE = (45, 38, 32, 255)


class Bild:
    def __init__(self):
        self.im = Image.new("RGBA", (B * S, H * S), (0, 0, 0, 0))
        self.d = ImageDraw.Draw(self.im)

    def p(self, x, y, z=0.0):      # Kachel-Koordinaten 0..1, z in Pixeln nach oben
        return ((B / 2 + (x - y) * B / 2) * S, (H - B / 2 + (x + y) * B / 4 - z) * S)

    def f(self, pkt, farbe, dick=5):
        self.d.polygon(pkt, fill=farbe)
        if dick:
            self.d.line(pkt + [pkt[0], pkt[1]], fill=TINTE, width=dick * S, joint="curve")

    def l(self, a, b, farbe=TINTE, dick=4):
        self.d.line([a, b], fill=farbe, width=int(dick * S))

    def schatten(self, x0, y0, x1, y1):
        ebene = Image.new("RGBA", self.im.size, (0, 0, 0, 0))
        ImageDraw.Draw(ebene).polygon([self.p(x0, y0), self.p(x1, y0), self.p(x1, y1), self.p(x0, y1)], fill=(30, 30, 20, 70))
        self.im = Image.alpha_composite(self.im, ebene)
        self.d = ImageDraw.Draw(self.im)

    # Quader: linke Seite (y1), rechte Seite (x1), Deckel
    def quader(self, x0, y0, x1, y1, z0, z1, farbe, deckel=None):
        self.f([self.p(x0, y1, z0), self.p(x1, y1, z0), self.p(x1, y1, z1), self.p(x0, y1, z1)], ton(farbe, 1.0))
        self.f([self.p(x1, y1, z0), self.p(x1, y0, z0), self.p(x1, y0, z1), self.p(x1, y1, z1)], ton(farbe, 0.78))
        self.f([self.p(x0, y0, z1), self.p(x1, y0, z1), self.p(x1, y1, z1), self.p(x0, y1, z1)], deckel or ton(farbe, 1.18))

    def platte(self, x0, y0, x1, y1):      # gepflasterter Stellplatz
        self.quader(x0, y0, x1, y1, 0, 10, (168, 162, 150), (190, 184, 170))
        n = 6
        for i in range(1, n):
            t = i / n
            self.l(self.p(x0 + (x1 - x0) * t, y0, 10), self.p(x0 + (x1 - x0) * t, y1, 10), (140, 134, 122, 255), 2)
            self.l(self.p(x0, y0 + (y1 - y0) * t, 10), self.p(x1, y0 + (y1 - y0) * t, 10), (140, 134, 122, 255), 2)

    def ellipse(self, m, rx, ry, farbe, dick=5):
        self.d.ellipse([m[0] - rx * S, m[1] - ry * S, m[0] + rx * S, m[1] + ry * S], fill=farbe, outline=TINTE, width=dick * S)

    def zylinder(self, x, y, r, z0, z1, farbe, deckel=None):
        u, o = self.p(x, y, z0), self.p(x, y, z1)
        self.ellipse(u, r, r / 2, ton(farbe, 0.8))
        self.d.rectangle([u[0] - r * S, o[1], u[0] + r * S, u[1]], fill=ton(farbe, 1.0))
        self.d.rectangle([u[0] + r * 0.35 * S, o[1], u[0] + r * S, u[1] + r * 0.2 * S], fill=ton(farbe, 0.8))
        for s in (-1, 1):
            self.l((u[0] + s * r * S, o[1]), (u[0] + s * r * S, u[1]), TINTE, 5)
        self.ellipse(o, r, r / 2, deckel or ton(farbe, 1.2))

    def fertig(self, name):
        im = self.im.resize((B, H), Image.LANCZOS)
        oben = im.getbbox()[1]
        im = im.crop((0, max(0, oben - 4), B, H))     # Breite und Unterkante bleiben
        im.save(ZIEL / f"box_{name}.png")
        print(name, im.size)


def ton(f, k):
    return tuple(min(255, int(c * k)) for c in f[:3]) + (255,)


def blaetter(b, x0, y0, x1, y1, z, farben, n, r=13):
    for _ in range(n):
        m = b.p(random.uniform(x0, x1), random.uniform(y0, y1), z + random.uniform(0, 26))
        b.ellipse(m, r * random.uniform(0.7, 1.3), r * 0.6, random.choice(farben), 2)


def pfeile(b, mitte, r, farbe=(255, 255, 255, 255)):     # Recycling-Zeichen: drei Pfeile im Kreis
    for i in range(3):
        a = i * 120 - 90
        b.d.arc([mitte[0] - r * S, mitte[1] - r * S, mitte[0] + r * S, mitte[1] + r * S], a, a + 85, fill=farbe, width=int(r * 0.32 * S))
        w = math.radians(a + 92)
        s = (mitte[0] + math.cos(w) * r * 0.85 * S, mitte[1] + math.sin(w) * r * 0.85 * S)
        t = w + math.pi / 2
        q = r * 0.42 * S
        b.d.polygon([(s[0] + math.cos(t) * q * 1.3, s[1] + math.sin(t) * q * 1.3),
                     (s[0] + math.cos(w) * q, s[1] + math.sin(w) * q), (s[0] - math.cos(w) * q, s[1] - math.sin(w) * q)], fill=farbe)


def kompostbox():
    b = Bild()
    for x0, y0, voll in ((0.14, 0.36, 60), (0.52, 0.36, 110)):     # zwei Kaesten nebeneinander
        x1, y1 = x0 + 0.34, y0 + 0.34
        b.schatten(x0 + 0.03, y0 + 0.05, x1 + 0.09, y1 + 0.07)
        b.f([b.p(x0, y0), b.p(x1, y0), b.p(x1, y0, 150), b.p(x0, y0, 150)], (110, 78, 48, 255))
        b.f([b.p(x0, y1), b.p(x0, y0), b.p(x0, y0, 150), b.p(x0, y1, 150)], (98, 68, 42, 255))
        b.f([b.p(x0, y0, voll), b.p(x1, y0, voll), b.p(x1, y1, voll), b.p(x0, y1, voll)], (84, 60, 38, 255), 0)
        blaetter(b, x0 + .04, y0 + .04, x1 - .03, y1 - .03, voll, [(126, 158, 62, 255), (190, 130, 50, 255), (150, 84, 44, 255), (96, 70, 44, 255), (220, 120, 50, 255)], 46)
        for z in (4, 42, 80, 118):                                 # Latten vorne und rechts
            b.f([b.p(x0, y1, z), b.p(x1, y1, z), b.p(x1, y1, z + 28), b.p(x0, y1, z + 28)], ton((186, 138, 84), random.uniform(.94, 1.06)), 4)
            b.f([b.p(x1, y1, z), b.p(x1, y0, z), b.p(x1, y0, z + 28), b.p(x1, y1, z + 28)], ton((150, 108, 66), random.uniform(.94, 1.06)), 4)
        for e in ((x0, y1), (x1, y1), (x1, y0)):
            b.quader(e[0] - .018, e[1] - .018, e[0] + .018, e[1] + .018, 0, 164, (160, 116, 70))
    blaetter(b, .3, .8, .75, .9, 0, [(126, 158, 62, 255), (190, 130, 50, 255)], 8, 9)
    b.fertig("kompostbox")


def container(name, farbe, deckel, art):
    b = Bild()
    b.schatten(.16, .2, .98, .92)
    b.platte(.12, .16, .9, .84)
    x0, y0, x1, y1, z = .22, .3, .8, .7, 196
    b.quader(x0, y0, x1, y1, 22, z, farbe)
    for t in (.04, .96):                                        # Raeder
        b.ellipse(b.p(x0 + (x1 - x0) * t, y1, 18), 13, 15, (50, 50, 52, 255), 4)
    for t in (.2, .4, .6, .8):
        x = x0 + (x1 - x0) * t
        b.l(b.p(x, y1, 34), b.p(x, y1, z - 14), ton(farbe, .84), 4)
    # Rolldeckel
    b.f([b.p(x0, y1, z), b.p(x1, y1, z), b.p(x1, (y0 + y1) / 2, z + 46), b.p(x0, (y0 + y1) / 2, z + 46)], ton(deckel, 1.0))
    b.f([b.p(x1, y1, z), b.p(x1, y0, z), b.p(x1, (y0 + y1) / 2, z + 46)], ton(deckel, .78))
    for t in (.28, .72):                                        # Einwurf-Schlitze
        a, c = x0 + (x1 - x0) * (t - .16), x0 + (x1 - x0) * (t + .16)
        b.f([b.p(a, y1 - .05, z + 13), b.p(c, y1 - .05, z + 13), b.p(c, y1 - .11, z + 27), b.p(a, y1 - .11, z + 27)], (40, 40, 44, 255), 3)
    pfeile(b, b.p((x0 + x1) / 2, y1, 108), 34)
    if art == "papier":                                         # Stapel Papier und Kartons daneben
        b.quader(.83, .42, .95, .56, 10, 60, (196, 150, 98))
        b.quader(.84, .62, .96, .74, 10, 34, (228, 224, 210))
        b.quader(.845, .625, .955, .735, 34, 48, (240, 238, 226))
    b.fertig(name)


def altglas():
    b = Bild()
    b.schatten(.1, .34, 1.0, .82)
    b.platte(.05, .3, .95, .74)
    for x, f in ((.2, (74, 138, 84)), (.5, (226, 228, 222)), (.8, (148, 96, 56))):      # Gruen-, Weiss-, Braunglas
        u = b.p(x, .52, 14)
        r, hoch = 78, 150
        kasten = [u[0] - r * S, u[1] - (hoch + r) * S, u[0] + r * S, u[1] - (hoch - r) * S]
        b.ellipse(u, r, r / 2, ton(f, .8))
        b.d.rectangle([u[0] - r * S, u[1] - hoch * S, u[0] + r * S, u[1]], fill=ton(f, 1.0))
        b.d.pieslice(kasten, 180, 360, fill=ton(f, 1.12))
        b.d.polygon([(u[0] + r * .4 * S, u[1] - (hoch + r * .9) * S), (u[0] + r * .8 * S, u[1] - (hoch + r * .58) * S), (u[0] + r * S, u[1] - hoch * S), (u[0] + r * S, u[1] + 8 * S), (u[0] + r * .4 * S, u[1] + r * .44 * S)], fill=ton(f, .82))
        b.d.arc(kasten, 180, 360, fill=TINTE, width=5 * S)
        for s in (-1, 1):
            b.l((u[0] + s * r * S, u[1] - hoch * S), (u[0] + s * r * S, u[1]), TINTE, 5)
        b.l((u[0] - r * S, u[1] - 84 * S), (u[0] + r * S, u[1] - 84 * S), ton(f, .65), 4)
        b.ellipse((u[0] - 16 * S, u[1] - 148 * S), 25, 25, (70, 70, 74, 255), 4)        # Einwurfloch
        b.ellipse((u[0] - 16 * S, u[1] - 148 * S), 15, 15, (28, 28, 30, 255), 0)
        m = (u[0] - 14 * S, u[1] - 40 * S)                                             # Flasche als Zeichen
        b.d.rounded_rectangle([m[0] - 11 * S, m[1] - 14 * S, m[0] + 11 * S, m[1] + 28 * S], 5 * S, fill=(250, 250, 245, 255), outline=TINTE, width=3 * S)
        b.d.rectangle([m[0] - 4 * S, m[1] - 32 * S, m[0] + 4 * S, m[1] - 13 * S], fill=(250, 250, 245, 255), outline=TINTE, width=3 * S)
        ring = b.p(x, .52, 14 + hoch + r)
        b.d.arc([ring[0] - 13 * S, ring[1] - 20 * S, ring[0] + 13 * S, ring[1] + 8 * S], 170, 370, fill=TINTE, width=5 * S)
    b.fertig("altglas")


def windpumpe():
    b = Bild()
    b.schatten(.3, .34, .86, .78)
    b.quader(.56, .5, .86, .72, 0, 44, (150, 112, 74), (92, 152, 176, 255))          # Wassertrog
    fuss = [(.28, .28), (.54, .28), (.54, .54), (.28, .54)]
    spitze = 560
    def pf(i, z):
        k = 1 - z / spitze * .86
        return b.p(.41 + (fuss[i][0] - .41) * k, .41 + (fuss[i][1] - .41) * k, z)
    holz = (146, 120, 92, 255)
    for (i, j) in ((0, 1), (3, 0), (1, 2), (2, 3)):
        hell = holz if (i, j) in ((1, 2), (2, 3)) else ton(holz, .72)
        st = [0, 150, 280, 390, 480]
        for a, c in zip(st, st[1:]):
            for q in ((pf(i, a), pf(j, c)), (pf(j, a), pf(i, c)), (pf(i, c), pf(j, c))):
                b.l(*q, TINTE, 9); b.l(*q, hell, 4)
    for i in range(4):
        b.l(pf(i, 0), pf(i, spitze), TINTE, 15); b.l(pf(i, 0), pf(i, spitze), holz, 8)
    b.l(b.p(.41, .41, 0), b.p(.41, .41, spitze), (90, 96, 100, 255), 6)
    n = b.p(.41, .41, spitze + 20)
    fahne = [(n[0], n[1] - 6 * S), (n[0] + 120 * S, n[1] - 66 * S), (n[0] + 190 * S, n[1] - 108 * S), (n[0] + 190 * S, n[1] - 28 * S), (n[0] + 120 * S, n[1] - 42 * S), (n[0], n[1] + 8 * S)]
    b.f(fahne, (190, 74, 56, 255))
    for i in range(16):                                                              # Windrad
        a, w = math.tau * i / 16, .125
        pk = [(n[0] + math.cos(a + o) * r * .82 * S, n[1] + math.sin(a + o) * r * S) for r, o in ((34, -w), (150, -w), (150, w), (34, w))]
        b.f(pk, ton((206, 212, 214), 1.08 if i % 2 else .9), 3)
    b.d.ellipse([n[0] - 92 * .82 * S, n[1] - 92 * S, n[0] + 92 * .82 * S, n[1] + 92 * S], outline=TINTE, width=4 * S)
    b.ellipse(n, 22, 24, (120, 126, 130, 255), 5)
    b.fertig("windpumpe")


def algenduenger():
    b = Bild()
    b.schatten(.2, .24, .98, .9)
    b.quader(.16, .2, .84, .8, 0, 26, (178, 134, 84))                                  # Palette
    for t in (.25, .5, .75):
        b.l(b.p(.16, .2 + .6 * t, 26), b.p(.84, .2 + .6 * t, 26), (110, 80, 50, 255), 4)
    for x, y in ((.34, .36), (.66, .36), (.34, .66), (.66, .66)):
        b.zylinder(x, y, 78, 26, 176, (62, 142, 108), (96, 176, 138, 255))
        m = b.p(x, y, 92)
        b.d.rounded_rectangle([m[0] - 44 * S, m[1] - 12 * S, m[0] + 34 * S, m[1] + 52 * S], 8 * S, fill=(244, 240, 218, 255), outline=TINTE, width=3 * S)
        for w in (-1, 1):                                                            # Blatt-Zeichen
            c = (m[0] - 5 * S + w * 12 * S, m[1] + 14 * S)
            b.ellipse(c, 13, 8, (92, 160, 70, 255), 2)
        b.l((m[0] - 5 * S, m[1] + 12 * S), (m[0] - 5 * S, m[1] + 42 * S), (70, 120, 50, 255), 4)
        b.ellipse((b.p(x, y, 176)[0] + 26 * S, b.p(x, y, 176)[1]), 11, 6, (40, 70, 60, 255), 3)
    b.fertig("algenduenger")


random.seed(7)
kompostbox()
container("recyclingpapier", (66, 150, 92), (52, 120, 74), "papier")
container("altpapier", (58, 108, 176), (44, 82, 140), "")
altglas()
windpumpe()
algenduenger()
