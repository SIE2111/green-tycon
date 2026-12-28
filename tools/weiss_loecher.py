# Weisse Loecher in freigestellten Gebaeudebildern durchsichtig machen (Hintergrund zwischen Baum und Haus, unter Rutschen):
# das Freistellen kommt nur von aussen heran. Je Bild die Punkte im Loch eintragen; nach einem neuen Bild neu ablesen.
import os
from PIL import Image, ImageDraw
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
LOECHER = {"kindergarten_1": [(619, 206), (610, 217), (687, 242), (697, 263)], "schule_1": [(637, 358), (595, 341)], "kindergarten_2020_1": [(559, 195)], "supermarkt_2020_1": [(684, 277)],
           "altschule_1": [(617, 513), (298, 136), (634, 482), (343, 137)], "altschule_2000_1": [(651, 533), (304, 142), (587, 495)],
           "altschule_2020_1": [(300, 144)], "schule_2000_1": [(147, 279)], "supermarkt_2000_1": [(690, 258)],
           "feuerwehr_2020_1": [(165, 65), (224, 64), (169, 123), (224, 123), (162, 176)], "stadtcafe_2000_1": [(119, 340), (71, 362)]}
# Umgekehrt: Hier hat das Freistellen zu viel weggenommen (weisses Autodach, Sonnenschirm, Tonne). Je Bild Vielecke, die ganz deckend werden.
FUELLEN = {"apotheke_1": [[(30, 700), (384, 560), (740, 700), (384, 895)]],
           "rettung_2020_1": [[(172, 268), (228, 241), (274, 261), (212, 288)], [(92, 287), (95, 277), (108, 277), (113, 287)]],
           "stadtcafe_2000_1": [[(55, 306), (65, 288), (107, 279), (149, 287), (163, 310), (140, 331), (107, 336), (74, 329)]],
           "kiosk_2000_1": [[(573, 327), (604, 314), (634, 327), (628, 394), (603, 404), (577, 390)]],
           "stadtcafe_1": [[(356, 588), (388, 588), (388, 616), (356, 616)]]}
for name in sorted(LOECHER.keys() | FUELLEN.keys()):
    punkte = LOECHER.get(name, [])
    pfad = "assets/gebaeude/%s.png" % name
    bild = Image.open(pfad)
    info = bild.info
    b = bild.convert("RGBA")
    p = b.load()
    n = 0
    for vieleck in FUELLEN.get(name, []):
        maske = Image.new("L", b.size)
        ImageDraw.Draw(maske).polygon(vieleck, fill=255)
        for y in range(b.height):
            for x in range(b.width):
                if maske.getpixel((x, y)) and p[x, y][3] < 255:
                    p[x, y] = (*(p[x, y][:3] if p[x, y][3] or sum(p[x, y][:3]) > 60 else (243, 242, 238)), 255)   # ohne Farbe: weiss
                    n += 1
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
