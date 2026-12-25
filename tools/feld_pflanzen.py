"""Schneidet einzelne Pflanzen aus den Feldbildern, damit FeldFahrzeug.gd sie maehen und wachsen lassen kann.
Aufruf (im Projektordner):  python tools/feld_pflanzen.py"""
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

def laden(n):
    return np.array(Image.open("assets/gebaeude/%s_1.png" % n).convert("RGBA")).astype(int)

def speichern(a, m, box, name):
    b = a.copy()
    b[..., 3] = (b[..., 3] * m).astype(int)
    im = Image.fromarray(b.astype(np.uint8), "RGBA").crop(box)
    im.crop(im.getbbox()).save("assets/felder/%s.png" % name)

def form(a, *teile):
    im = Image.new("L", (a.shape[1], a.shape[0]), 0)
    d = ImageDraw.Draw(im)
    for art, p in teile:
        getattr(d, art)(p, fill=255)
    return np.asarray(im) > 0

def dick(m, n):
    return np.asarray(Image.fromarray((m * 255).astype(np.uint8), "L").filter(ImageFilter.MaxFilter(n))) > 0

def gruen(a):
    return (a[..., 1] > a[..., 0] + 4) & (a[..., 1] > a[..., 2] + 10)

# Sonnenblume ganz vorne: Kopf rund, darunter Stiel und Blaetter (gruen samt Umriss)
a = laden("sonnenblumen")
kopf = form(a, ("ellipse", (272, 303, 324, 353)))
stiel = dick(gruen(a), 3) & form(a, ("rectangle", (268, 345, 332, 442)))
speichern(a, kopf | stiel, (264, 298, 336, 446), "sonnenblume")

# Weizen: ein Buendel aus der vorderen Halmwand, oben gezackt, unten auslaufend
a = laden("getreidefeld")
p = [(300, 418), (297, 345), (303, 318), (307, 336), (312, 306), (317, 334), (323, 310), (328, 338), (334, 316), (337, 345), (340, 410), (330, 422), (312, 424)]
speichern(a, form(a, ("polygon", p)) & (a[..., 2] < a[..., 0]), (290, 300, 345, 428), "weizen")   # ohne die Kornblume
# Strohballen
speichern(a, form(a, ("polygon", [(572, 250), (590, 222), (622, 208), (664, 212), (690, 236), (688, 280), (660, 310), (628, 318), (592, 300), (574, 280)])), (565, 200, 700, 325), "strohballen")

# Kartoffelpflanze: Blaetter und weisse Blueten
a = laden("kartoffelacker")
bereich = form(a, ("ellipse", (270, 286, 342, 368)))
weiss = (a[..., 0] > 190) & (a[..., 2] > 185) & (a[..., 1] > 175)
speichern(a, dick(gruen(a) | weiss, 3) & bereich, (258, 280, 354, 376), "kartoffel")

# Klee: ein Fleck Blaetter mit Blueten aus der Mitte
a = laden("kleefeld")
bereich = form(a, ("ellipse", (340, 250, 424, 300)))
weiss = (a[..., 2] > 150) & (a[..., 0] > 160)
weich = np.asarray(Image.fromarray((bereich * 255).astype(np.uint8), "L").filter(ImageFilter.GaussianBlur(5))) / 255.0
speichern(a, weich, (330, 240, 434, 310), "klee")
speichern(a, form(a, ("polygon", [(334, 328), (392, 294), (442, 330), (434, 342), (436, 412), (394, 436), (382, 418), (346, 416), (336, 396), (345, 340)])), (330, 290, 448, 440), "bienenstock")
a = laden("kartoffelacker")
speichern(a, form(a, ("polygon", [(342, 378), (380, 362), (398, 370), (400, 340), (446, 318), (494, 342), (494, 390), (442, 420), (444, 436), (392, 428), (382, 440), (340, 418), (338, 412)])), (335, 312, 498, 442), "kisten")
