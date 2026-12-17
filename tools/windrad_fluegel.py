# -*- coding: utf-8 -*-
# Trennt bei den Windrad-Bildern die Fluegel ab, damit sie sich auf der Karte drehen koennen.
# Ergebnis in assets/windrad/: <id>.png (ohne Fluegel), <id>_<n>_f.png (ein Fluegel, zeigt nach oben),
# <id>_<n>_n.png (Nabe) und scripts/WindradDaten.gd. Neu ausfuehren, wenn ein Bild ersetzt wird.
import math
import numpy as np
import cv2
from PIL import Image, ImageDraw

# je Windrad: Nabe und die drei Fluegelspitzen in Bildpunkten
ROTOREN = {
    "wind": [[(406, 233), (397, 3), (578, 329), (235, 388)]],
    "windpark": [[(191, 202), (196, 72), (269, 245), (106, 272)],
                 [(393, 112), (399, 2), (471, 157), (311, 187)],
                 [(594, 218), (566, 108), (681, 236), (525, 312)]],
    "offshore": [[(167, 228), (160, 103), (229, 288), (84, 283)],
                 [(385, 117), (385, 3), (464, 171), (297, 163)],
                 [(589, 224), (571, 106), (675, 291), (497, 284)],
                 [(369, 341), (364, 226), (464, 413), (301, 384)]],
    "riesenwindrad": [[(399, 175), (409, 3), (529, 257), (258, 281)]],
    "repowering": [[(189, 220), (180, 76), (298, 323), (79, 276)],
                   [(440, 138), (466, 3), (530, 257), (325, 167)]],
    "hybridkraftwerk": [[(128, 176), (139, 75), (196, 204), (63, 254)],
                        [(268, 105), (268, 4), (346, 147), (199, 181)]],
}

def fluegel_maske(groesse, nabe, spitze, innen):
    m = Image.new("L", groesse, 0)
    hx, hy = nabe
    dx, dy = spitze[0] - hx, spitze[1] - hy
    l = math.hypot(dx, dy)
    ux, uy = dx / l, dy / l
    px, py = -uy, ux
    profil = [(innen, 0.09), (0.25, 0.15), (0.45, 0.13), (0.75, 0.10), (1.0, 0.075), (1.09, 0.05)]
    oben = [(hx + ux * l * t + px * l * w / 2, hy + uy * l * t + py * l * w / 2) for t, w in profil]
    unten = [(hx + ux * l * t - px * l * w / 2, hy + uy * l * t - py * l * w / 2) for t, w in reversed(profil)]
    ImageDraw.Draw(m).polygon(oben + unten, fill=255)
    return np.array(m), l

daten = []
for bid, rotoren in ROTOREN.items():
    bild = np.array(Image.open("assets/gebaeude/%s_1.png" % bid).convert("RGBA"))
    h, b = bild.shape[:2]
    weg = np.zeros((h, b), np.uint8)
    teile = []
    for n, (nabe, *spitzen) in enumerate(rotoren):
        for s in spitzen:
            maske, _ = fluegel_maske((b, h), nabe, s, 0.11)
            weg = np.maximum(weg, maske)
        # der obere Fluegel wird zum drehbaren Fluegel
        oben = spitzen[0]
        maske, l = fluegel_maske((b, h), nabe, oben, 0.04)
        teil = bild.copy()
        teil[:, :, 3] = np.where(maske > 0, teil[:, :, 3], 0)
        winkel = math.degrees(math.atan2(oben[0] - nabe[0], nabe[1] - oben[1]))   # 0 = nach oben
        r = int(l * 1.1)
        aus = Image.fromarray(teil).crop((nabe[0] - r, nabe[1] - r, nabe[0] + r, nabe[1] + r))
        aus = aus.rotate(winkel, Image.BICUBIC, center=(r, r))
        aus.save("assets/windrad/%s_%d_f.png" % (bid, n))
        rn = max(5, int(l * 0.075))
        kappe = Image.new("L", (b, h), 0)
        ImageDraw.Draw(kappe).ellipse((nabe[0] - rn, nabe[1] - rn, nabe[0] + rn, nabe[1] + rn), fill=255)
        nb = bild.copy()
        nb[:, :, 3] = np.minimum(nb[:, :, 3], np.array(kappe))
        Image.fromarray(nb).crop((nabe[0] - rn, nabe[1] - rn, nabe[0] + rn, nabe[1] + rn)).save("assets/windrad/%s_%d_n.png" % (bid, n))
        teile.append("Vector2(%d, %d)" % nabe)
    weg = cv2.dilate(weg, np.ones((5, 5), np.uint8))
    rgb = bild[:, :, :3].copy()
    alpha = bild[:, :, 3].copy()
    rgb[alpha < 40] = 0
    # wo ringsum nichts ist, wird es durchsichtig, sonst wird der Hintergrund ergaenzt
    alpha_neu = cv2.inpaint(np.where(weg > 0, 0, alpha).astype(np.uint8), weg, 4, cv2.INPAINT_TELEA)
    alpha_neu = np.where(alpha_neu > 128, 255, 0).astype(np.uint8)
    rgb_neu = cv2.inpaint(rgb, weg, 4, cv2.INPAINT_TELEA)
    aus = bild.copy()
    aus[weg > 0, :3] = rgb_neu[weg > 0]
    aus[:, :, 3] = np.where(weg > 0, alpha_neu, alpha)
    # abgeschnittene Reste, die frei in der Luft haengen, wegwerfen: nur das groesste Stueck bleibt
    anzahl, marken, werte, _ = cv2.connectedComponentsWithStats((aus[:, :, 3] > 40).astype(np.uint8), 8)
    haupt = 1 + int(np.argmax(werte[1:, cv2.CC_STAT_AREA]))
    aus[:, :, 3] = np.where((marken == haupt), aus[:, :, 3], 0)
    Image.fromarray(aus).save("assets/windrad/%s.png" % bid)
    daten.append('\t"%s": [%s],' % (bid, ", ".join(teile)))

open("scripts/WindradDaten.gd", "w", encoding="utf-8", newline="\n").write(
    "extends RefCounted\n# Erzeugt von tools/windrad_fluegel.py: Naben der drehbaren Windraeder in Bildpunkten\n"
    "const NABEN := {\n" + "\n".join(daten) + "\n}\n")

# Kontrollbild: Fluegel um 60 Grad weitergedreht
blatt = Image.new("RGBA", (2304, 1710), (90, 120, 90, 255))
for i, (bid, rotoren) in enumerate(ROTOREN.items()):
    im = Image.open("assets/windrad/%s.png" % bid).convert("RGBA")
    for n, (nabe, *_) in enumerate(rotoren):
        f = Image.open("assets/windrad/%s_%d_f.png" % (bid, n))
        k = Image.open("assets/windrad/%s_%d_n.png" % (bid, n))
        r = f.width // 2
        for w in (60, 180, 300):
            im.alpha_composite(f.rotate(-w, Image.BICUBIC, center=(r, r)), (nabe[0] - r, nabe[1] - r)) if nabe[0] >= r and nabe[1] >= r else None
            if nabe[0] < r or nabe[1] < r:
                lage = Image.new("RGBA", im.size)
                lage.paste(f.rotate(-w, Image.BICUBIC, center=(r, r)), (nabe[0] - r, nabe[1] - r))
                im.alpha_composite(lage)
        im.alpha_composite(k, (nabe[0] - k.width // 2, nabe[1] - k.height // 2))
    blatt.alpha_composite(im, ((i % 3) * 768, (i // 3) * 855))
blatt.resize((1536, 1140)).save("C:/Users/micha/AppData/Local/Temp/claude/s/029097802860/scratchpad/wd.png")
print("fertig")
