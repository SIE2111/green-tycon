# Weisse Loecher in freigestellten Gebaeudebildern durchsichtig machen (Hintergrund zwischen Baum und Haus, unter Rutschen):
# das Freistellen kommt nur von aussen heran. Je Bild die Punkte im Loch eintragen; nach einem neuen Bild neu ablesen.
import os
from PIL import Image
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
LOECHER = {"schule_1": [(637, 358), (595, 341)], "kindergarten_2020_1": [(559, 195)], "supermarkt_2020_1": [(684, 277)],
           "altschule_1": [(617, 513), (298, 136), (634, 482), (343, 137)], "altschule_2000_1": [(651, 533), (304, 142), (587, 495)],
           "altschule_2020_1": [(300, 144)], "schule_2000_1": [(147, 279)], "supermarkt_2000_1": [(690, 258)]}
for name, punkte in LOECHER.items():
    pfad = "assets/gebaeude/%s.png" % name
    bild = Image.open(pfad)
    info = bild.info
    b = bild.convert("RGBA")
    p = b.load()
    n = 0
    for start in punkte:
        offen = [start]
        while offen:
            x, y = offen.pop()
            if not (0 <= x < b.width and 0 <= y < b.height) or p[x, y][3] == 0 or min(p[x, y][:3]) < 205:
                continue
            p[x, y] = (*p[x, y][:3], 0)
            n += 1
            offen += [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)]
    from PIL.PngImagePlugin import PngInfo
    merker = PngInfo()
    for k, v in info.items():
        if isinstance(v, str):
            merker.add_text(k, v)
    if n:
        b.save(pfad, pnginfo=merker)
    print(name, n)
