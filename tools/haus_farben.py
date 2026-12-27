"""Staedtische Haeuser von 1980: jede Fassade bekommt eine eigene Farbe und Schmutz, die Schule ein Schild
(Wunsch des Nutzers 27.12.2026: Die Fronten waren alle gleich grau). Je Bild die Wandflaechen als Vierecke
[oben links, oben rechts, unten rechts, unten links]; nach einem neuen Bild neu ablesen. Laeuft je Bild nur einmal (Merker im PNG)."""
import os
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont
from PIL.PngImagePlugin import PngInfo
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
HAEUSER = {
    "schule_1": [(255, 200, 70), [[(62, 180), (205, 245), (205, 500), (62, 432)], [(205, 245), (610, 72), (606, 330), (205, 500)]]],
    "krankenhaus_1": [(200, 214, 188), [[(85, 155), (250, 232), (250, 518), (85, 437)], [(250, 232), (608, 82), (606, 365), (250, 518)]]],
    "supermarkt_1": [(236, 168, 138), [[(78, 155), (302, 262), (302, 442), (78, 322)], [(302, 262), (650, 108), (650, 155), (302, 305)]]],
    "bankhaus_1": [(206, 178, 138), [[(122, 125), (355, 238), (355, 540), (122, 420)], [(355, 238), (636, 122), (636, 410), (355, 540)]]],
    "polizei_1": [(160, 192, 150), [[(104, 262), (290, 352), (290, 602), (104, 505)], [(290, 352), (602, 218), (602, 460), (290, 602)]]],
    "arzt_1": [(160, 188, 218), [[(160, 122), (318, 195), (318, 402), (160, 330)], [(318, 195), (572, 85), (572, 300), (318, 402)]]],
    "kindergarten_1": [(250, 178, 110), [[(87, 158), (256, 240), (256, 382), (87, 300)], [(256, 240), (606, 95), (604, 240), (256, 382)]]],
    "feuerwehr_1": [(214, 150, 122), [[(84, 250), (260, 335), (260, 485), (84, 402)], [(260, 335), (604, 192), (604, 300), (260, 485)],
                                      [(144, 28), (196, 50), (196, 252), (144, 228)], [(196, 50), (245, 35), (245, 240), (196, 252)]]],
    "rettung_1": [(226, 206, 150), [[(82, 145), (285, 235), (285, 395), (82, 300)], [(285, 235), (520, 135), (520, 270), (285, 395)], [(520, 135), (606, 98), (606, 205), (520, 212)]]],
}
FREI = {"schule_1": (384, 178, 436, 236), "bankhaus_1": (454, 214, 534, 316)}      # Uhr und Muenze behalten ihre Farbe
SCHILD = {"schule_1": ("VOLKSSCHULE", (218, 234), (470, 126), 46)}     # Text, unten links, unten rechts, Hoehe: steht auf der Dachkante
for name, (farbe, waende) in HAEUSER.items():
    pfad = "assets/gebaeude/%s.png" % name
    bild = Image.open(pfad)
    info = {k: v for k, v in bild.info.items() if isinstance(v, str)}
    if "fassade" in info and "--neu" not in sys.argv:
        continue
    b = bild.convert("RGBA")
    a = np.asarray(b).astype(np.float32)
    rgb = a[..., :3]
    hell = rgb.mean(axis=2)
    satt = (rgb.max(axis=2) - rgb.min(axis=2)) / np.maximum(rgb.max(axis=2), 1)
    maske = np.zeros(hell.shape, np.float32)
    oben = np.zeros(hell.shape, np.float32)      # 0 = unter dem Dach, 1 = am Boden
    ys, xs = np.mgrid[0:hell.shape[0], 0:hell.shape[1]].astype(np.float32)
    for ol, o_r, ur, ul in waende:
        m = Image.new("L", b.size)
        ImageDraw.Draw(m).polygon([ol, o_r, ur, ul], fill=255)
        m = np.asarray(m) > 0
        t = np.clip((xs - ol[0]) / max(1, o_r[0] - ol[0]), 0, 1)
        y0 = ol[1] + (o_r[1] - ol[1]) * t
        y1 = ul[1] + (ur[1] - ul[1]) * t
        oben[m] = np.clip((ys - y0) / np.maximum(1, y1 - y0), 0, 1)[m]
        maske[m] = 1
    if name in FREI:
        m = Image.new("L", b.size)
        ImageDraw.Draw(m).ellipse(FREI[name], fill=255)
        maske[np.asarray(m) > 0] = 0
    maske *= np.clip((hell - 125) / 40, 0, 1) * np.clip((0.34 - satt) / 0.08, 0, 1)
    r = np.random.default_rng(sum(map(ord, name)))
    streifen = np.repeat(r.random((1, hell.shape[1])), hell.shape[0], axis=0).astype(np.float32)
    streifen = np.asarray(Image.fromarray((streifen * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(1.6))) / 255.0
    flecken = Image.fromarray((r.random((hell.shape[0] // 22 + 1, hell.shape[1] // 22 + 1)) * 255).astype(np.uint8)).resize(b.size, Image.BICUBIC)
    flecken = np.asarray(flecken) / 255.0
    russ = np.clip((streifen - 0.45) * 4, 0, 1) * np.clip(1 - oben * 1.6, 0, 1) * 0.3      # laeuft unter dem Dach herunter
    russ += np.clip((oben - 0.72) / 0.28, 0, 1) * (0.12 + 0.2 * flecken)                    # Spritzwasser und Staub unten
    russ += np.clip(flecken - 0.5, 0, 1) * 0.42 + 0.05
    ton = 0.18 + 0.82 * np.array(farbe, np.float32) / 235.0
    neu = rgb * ton * (1 - russ[..., None] * np.array([0.9, 1.0, 1.1], np.float32))
    a[..., :3] = rgb + (np.clip(neu, 0, 255) - rgb) * maske[..., None]
    b = Image.fromarray(a.astype(np.uint8), "RGBA")
    if name in SCHILD:
        text, ul, ur, h = SCHILD[name]
        lang = int(((ur[0] - ul[0]) ** 2 + (ur[1] - ul[1]) ** 2) ** 0.5) * 3
        tafel = Image.new("RGBA", (lang, h * 3), (244, 232, 196, 255))
        d = ImageDraw.Draw(tafel)
        d.rectangle([0, 0, lang - 1, h * 3 - 1], outline=(52, 44, 38, 255), width=6)
        g = 40
        while True:
            f = ImageFont.truetype("C:/Windows/Fonts/arialbd.ttf", g + 2)
            q = d.textbbox((0, 0), text, font=f)
            if q[2] - q[0] > lang - 40 or q[3] - q[1] > h * 3 - 44:
                break
            g += 2
        f = ImageFont.truetype("C:/Windows/Fonts/arialbd.ttf", g)
        d.text((lang / 2, h * 1.5), text, font=f, fill=(92, 40, 30, 255), anchor="mm")
        # Parallelogramm: x bleibt, y folgt der Dachkante (dreifach gross gerechnet, dann verkleinert)
        B, H = b.width * 3, b.height * 3
        x0, y0 = ul[0] * 3, (ul[1] - h) * 3
        breit = (ur[0] - ul[0]) * 3
        steil = (ur[1] - ul[1]) / (ur[0] - ul[0])
        gross = tafel.transform((B, H), Image.AFFINE, (lang / breit, 0, -x0 * lang / breit, -steil, 1, x0 * steil - y0), Image.BICUBIC)
        b.alpha_composite(gross.resize(b.size, Image.LANCZOS))
    m = PngInfo()
    for k, v in info.items():
        m.add_text(k, v)
    m.add_text("fassade", "1")
    b.save(pfad, pnginfo=m)
    print(name)
