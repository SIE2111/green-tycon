"""Nach dem Schneiden von Bogen V19 und A13: weisse Teile wieder deckend machen, die das Freistellen fuer Hintergrund hielt
(Schirm, Jacke, Kuehlbox, Fluegel). Je Bild Punkte in den Loechern (Mitte) oder Vielecke; nach neuem Bild neu ablesen."""
import os
from PIL import Image, ImageDraw
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
LOECHER = {"eis_alt_v": [(134, 20), (43, 78), (164, 13)], "eis_alt_h": [(45, 104), (71, 23), (60, 104), (99, 13), (54, 65)],
           "eis_rad_v": [(135, 29), (151, 150), (164, 13), (130, 159), (108, 11)], "eis_rad_h": [(84, 28), (130, 129), (114, 13), (59, 10)]}
KLEIN_BIS = 145      # kleine Loecher oberhalb der Raeder immer fuellen


def weiss_darunter(b, maske):
    unten = Image.new("RGBA", b.size, (246, 244, 238, 255))
    unten.alpha_composite(b)
    b.paste(unten, (0, 0), maske)


for n, punkte in LOECHER.items():
    pfad = "assets/verkehr/%s.png" % n
    b = Image.open(pfad).convert("RGBA")
    p = b.load()
    W, H = b.size
    maske = Image.new("L", b.size)
    m = maske.load()
    gesehen = set()
    for x0 in range(W):
        for y0 in range(H):
            if (x0, y0) in gesehen or p[x0, y0][3] > 200:
                continue
            stapel, c, rand = [(x0, y0)], [], False
            gesehen.add((x0, y0))
            while stapel:
                x, y = stapel.pop()
                c.append((x, y))
                for u, v in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                    if not (0 <= u < W and 0 <= v < H):
                        rand = True
                    elif (u, v) not in gesehen and p[u, v][3] <= 200:
                        gesehen.add((u, v))
                        stapel.append((u, v))
            mx, my = sum(q[0] for q in c) / len(c), sum(q[1] for q in c) / len(c)
            if not rand and (len(c) <= 20 and my < KLEIN_BIS or any(abs(q[0] - a) < 4 and abs(q[1] - e) < 4 for a, e in punkte for q in c)):
                for q in c:
                    m[q] = 255
    weiss_darunter(b, maske)
    b.save(pfad)
b = Image.open("assets/items/gearless.png").convert("RGBA")
f = b.width / 490
maske = Image.new("L", b.size)
for v in [[(120, 0), (163, 0), (171, 100), (155, 200), (118, 195)], [(4, 318), (70, 270), (100, 300), (8, 352)], [(150, 275), (190, 285), (298, 443), (270, 463)], [(282, 322), (365, 322), (362, 428), (285, 428)]]:
    ImageDraw.Draw(maske).polygon([(x * f, y * f) for x, y in v], fill=255)
weiss_darunter(b, maske)
b.save("assets/items/gearless.png")
