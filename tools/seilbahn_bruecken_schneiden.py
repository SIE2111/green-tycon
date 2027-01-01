# Bogen BR1 (Strassenbruecke), BR2 (Stahlbogen), SB1 (Seilbahn) -> assets/landschaft. Magenta wird herausgerechnet.
# Prompts: docs/seilbahn_staumauer_bogen.md. Die Schlucht mit Wehr (Bogen SW1) schneidet tools/schlucht_schneiden.py.
import os
import numpy as np
from PIL import Image, ImageDraw

os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))


def frei(name):
    p = np.asarray(Image.open('assets/bogen_roh/%s.jpeg' % name).convert('RGB')).astype(float)
    r, g, b = p[..., 0], p[..., 1], p[..., 2]
    m = np.clip((np.minimum(r, b) - g - 20) / 180.0, 0, 1)      # Anteil Magenta
    a = 1 - m
    farbe = (p - m[..., None] * np.array([250.0, 0.0, 250.0])) / np.maximum(a, 0.05)[..., None]
    farbe = np.clip(farbe, 0, 255)
    rest = np.maximum(np.minimum(farbe[..., 0], farbe[..., 2]) - farbe[..., 1] - 12, 0)   # Rosa-Saum
    farbe[..., 0] -= rest
    farbe[..., 2] -= rest
    a[a < 0.12] = 0
    return Image.fromarray(np.dstack([farbe, a * 255]).astype('uint8'), 'RGBA')


def speichern(bild, ziel, breit):
    bild = bild.crop(bild.getchannel('A').point(lambda x: 255 if x > 40 else 0).getbbox())
    if bild.width > breit:
        bild = bild.resize((breit, round(bild.height * breit / bild.width)), Image.LANCZOS)
    bild.save('assets/landschaft/%s.png' % ziel)
    print(ziel, bild.size)


speichern(frei('bogen_BR1'), 'bruecke_stein', 2576)
speichern(frei('bogen_BR2'), 'bahnbruecke_bogen', 1200)
s = frei('bogen_SB1')
h = s.width // 2
for i, ziel in enumerate(['tal', 'berg', 'stuetze', 'gondel']):
    x, y = (i % 2) * h, (i // 2) * h
    speichern(s.crop((x, y, x + h, y + h)), 'seilbahn_' + ziel, 512)


# Talstation: Das Seil kommt von hinten ins Dach (Seilbahn.gd), das offene Tor vorne zeigte vom Seil weg (1.1.2027).
# Darum wird es mit Brettern, einem Fenster und dem Steinsockel geschlossen. Punkte in seilbahn_tal.png (512 breit).
def tor_zu():
    im = Image.open('assets/landschaft/seilbahn_tal.png').convert('RGBA')
    holz = im.crop((348, 118, 396, 136))
    wand = Image.new('RGBA', im.size)
    for x in range(312, 430, holz.width):
        for y in range(130, 290, holz.height):
            wand.paste(holz, (x, y))
    d = ImageDraw.Draw(wand)
    for x in range(318, 420, 10):
        d.line([(x, 130), (x, 290)], fill=(70, 42, 30, 190), width=1)
    d.polygon([(322, 265), (414, 219), (414, 235), (322, 281)], fill=(178, 166, 150, 255), outline=(60, 48, 40, 255))
    maske = Image.new('L', im.size, 0)
    ImageDraw.Draw(maske).polygon([(322, 178), (398, 140), (414, 150), (414, 235), (322, 281)], fill=255)
    im.paste(wand, (0, 0), maske)
    fenster = im.crop((280, 221, 312, 268))
    form = Image.new('L', fenster.size, 0)
    ImageDraw.Draw(form).polygon([(0, 16), (32, 0), (32, 31), (0, 47)], fill=255)
    im.paste(fenster, (352, 184), form)
    d = ImageDraw.Draw(im)
    d.line([(322, 178), (322, 281), (414, 235), (414, 150)], fill=(45, 28, 20, 255), width=2)
    im.save('assets/landschaft/seilbahn_tal.png')


tor_zu()
