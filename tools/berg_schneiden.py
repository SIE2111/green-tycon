# Bogen B2 (grosser Berg, docs/bach_bogen.md) -> assets/landschaft/gebirge.png und bergtunnel.png (der Bogen vor den Autos).
# Das Bild wird gespiegelt: Dann laeuft die Strasse im Tunnel in x-Richtung, genau auf der aeusseren Ringstrasse.
# Bogen B3 (Burg) und B4 (Almhuetten) kommen nach assets/gebaeude_roh, danach gebaeude_freistellen.py.
import os
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
import tunnel_breit

os.chdir(os.path.join(os.path.dirname(__file__), '..'))
im = Image.open('assets/bogen_roh/bogen_B2.jpeg').convert('RGB')
F = im.width / 1400.0     # alle Punkte unten sind im 1400er Bild abgelesen
a = np.asarray(im).astype(float)
hell = a.min(axis=2)
weiss = hell > 243
schwelle = Image.fromarray((weiss * 255).astype('uint8'), 'L').copy()
print([schwelle.getpixel(e) for e in [(0, 0), (im.width - 1, 0)]], weiss.mean())
for ecke in [(0, 0), (im.width - 1, 0), (0, im.height - 1), (im.width - 1, im.height - 1)]:
    if schwelle.getpixel(ecke) == 255:
        ImageDraw.floodfill(schwelle, ecke, 128)
aussen = np.asarray(schwelle) == 128
print('aussen', aussen.mean())
drin = Image.fromarray(((~aussen) * 255).astype('uint8'), 'L')
alpha = np.asarray(drin.filter(ImageFilter.MinFilter(5)).filter(ImageFilter.GaussianBlur(1.2))).astype(float) / 255
alpha = np.where(aussen, 0, alpha)
# weisse Luecken zwischen den Tannen an den Seiten (nicht in der Mitte, dort liegt Schnee)
spalte = np.arange(a.shape[1])[None, :] / F
luecke = (hell > 222) & (a.max(axis=2) - hell < 14) & ((spalte < 250) | (spalte > 1130))
luecke = Image.fromarray((luecke * 255).astype('uint8'), 'L').filter(ImageFilter.MaxFilter(5)).filter(ImageFilter.GaussianBlur(1))
alpha *= 1 - np.asarray(luecke).astype(float) / 255
# der Rasen unten laeuft als blasse Farbe aus: je heller, desto durchsichtiger
y = np.arange(a.shape[0])[:, None] / F
blass = np.clip((235 - hell) / 120.0, 0, 1)
unten = np.clip((y - 850) / 60.0, 0, 1)
saum = np.clip((np.asarray(drin.filter(ImageFilter.GaussianBlur(20 * F))).astype(float) / 255 - 0.5) * 2, 0, 1)
alpha *= 1 - unten * (1 - np.maximum(blass, saum)) 
alpha *= 1 - unten * (1 - np.clip(saum * 2.2, 0, 1))
# Weiss aus halb durchsichtigen Stellen herausrechnen
farbe = np.where(alpha[..., None] > 0.05, (a - 255 * (1 - alpha[..., None])) / np.maximum(alpha[..., None], 0.05), a)
farbe = np.clip(farbe, 0, 255)

def maske(punkte, weich):
    m = Image.new('L', im.size, 0)
    ImageDraw.Draw(m).polygon([(x * F, y * F) for x, y in punkte], fill=255)
    return np.asarray(m.filter(ImageFilter.GaussianBlur(weich * F))).astype(float) / 255
# der gemalte Weg vor dem Tunnel faellt weg, dort liegt die echte Strasse
M, U, HB, HH = 691.0, 1244.0, 672.0, 366.0      # Mitte, vorderste Ecke, halbe Breite, halbe Hoehe der Raute
def bild(x, y):   # Kachel im Grundstueck 18 x 18 -> 1400er Bild
    dx, dy = (x - y) / 18, (x + y) / 18 - 1
    return M - dx * HB, U - HH + dy * HH
weg = maske([bild(11.25, 15.93), bild(19, 15.93), bild(19, 17.07), bild(11.25, 17.07)], 1.6)   # genau eine Kachel breit
OEFFNUNG = [(856, 1064), (855, 1022), (862, 1001), (876, 988), (893, 985), (909, 990), (921, 1003), (928, 1022), (930, 1078)]
# im Tunnel geht die echte Strasse weiter und wird nach hinten dunkler (Wunsch des Nutzers 29.12.2026)
innen = maske(OEFFNUNG + [bild(11.5, 17.07), bild(11.5, 15.93)], 0.5) * maske([bild(7, 15.97), bild(11.6, 15.97), bild(11.6, 17.03), bild(7, 17.03)], 0.5)
tief = (-(spalte - M) / HB + (y - U + HH) / HH + 1) * 9        # x-Kachel jedes Bildpunkts
alpha_berg = alpha * (1 - np.maximum(weg, innen * np.clip((tief - 8.6) / 2.6, 0, 1)))

b = np.dstack([farbe, alpha_berg * 255]).astype('uint8')
# Bild so zuschneiden, dass die Raute von 18 x 18 Kacheln genau die Breite fuellt; hoch wird es etwas gestaucht (2:1)
B = 2304
def zuschnitt(arr):
    r = Image.fromarray(arr, 'RGBA').crop((int((M - HB) * F), int(150 * F), int((M + HB) * F), int(U * F)))
    k = B / r.width
    r = r.resize((B, round(r.height * k * (HB / 2) / HH)), Image.LANCZOS)
    return r.transpose(Image.FLIP_LEFT_RIGHT)
def fertig(x, y):   # 1400er Bild -> Punkt im fertigen (gespiegelten) Bild
    k = B / (2 * HB)
    return (M + HB - x) * k, (y - 150) * k * (HB / 2) / HH
# Zwei Portale (Wunsch des Nutzers 1.1.2027): schmal fuer die Strasse, breit fuer die Autobahn (tools/tunnel_breit.py)
UM = [fertig(*p) for p in [(795, 925), (990, 945), (1000, 1000), (990, 1092), (930, 1100), (855, 1078), (800, 1100), (790, 1000)]]
vorn = maske([(800, 930), (985, 955), (985, 1090), (925, 1086), (855, 1066), (800, 1100)], 1.2) * (1 - maske(OEFFNUNG, 0.7))
vorn = maske([(803, 933), (981, 962), (978, 1084), (936, 1084), (936, 1079), (850, 1064), (832, 1068), (805, 1000)], 1.0) * (1 - maske(OEFFNUNG, 0.8))
hinter = maske([(925, 960), (1095, 940), (1110, 1040), (1000, 1110), (935, 1085)], 2) * (1 - maske(OEFFNUNG, 0.8))
for endung, PORTAL in [('', dict(cx=806.0, cy=1448.0, steig=-0.16, breit=1.0, hoch=1.0)),
                       ('_breit', dict(cx=806.0, cy=1448.0, steig=-0.16, breit=1.35, hoch=1.1))]:
    g = tunnel_breit.setze(zuschnitt(b), UM, **PORTAL)
    g.save('assets/landschaft/gebirge%s.png' % endung)
    v = tunnel_breit.strecke(zuschnitt(np.dstack([farbe, np.maximum(vorn, hinter) * alpha * 255]).astype('uint8')), **PORTAL)
    box = v.getbbox()
    v.crop(box).save('assets/landschaft/gebirge_tunnel%s.png' % endung)
    print('bergtunnel', endung, g.size, box)


def punkt(x, y):   # 1400er Bild (nicht gespiegelt) -> Kachel im Grundstueck 18 x 18
    dx, dy = -(x - M) / HB, (y - U + HH) / HH
    return round((dx + dy + 1) * 9, 2), round((1 + dy - dx) * 9, 2)
for name, x, y in [('Tunnel', 893, 1070), ('Strasse aussen', 640, 1215), ('Burg', 675, 562), ('Rinne unten', 340, 1050), ('Kuppe links', 385, 592), ('Kuppe rechts', 1035, 620),
                   ('Alm oben', 640, 765), ('Alm links', 600, 880), ('Alm rechts', 940, 910), ('Zaun', 760, 930)]:
    print(name, punkt(x, y))
if '--haeuser' in sys.argv:
    Image.open('assets/bogen_roh/bogen_B3.jpeg').convert('RGB').save('assets/gebaeude_roh/burg_1.jpg', quality=95)
    h = Image.open('assets/bogen_roh/bogen_B4.jpeg').convert('RGB')
    w = h.width // 2
    for i, name in enumerate(['almhuette', 'almstall', 'almjause', 'almsolar']):
        h.crop((i % 2 * w, i // 2 * w, i % 2 * w + w, i // 2 * w + w)).save('assets/gebaeude_roh/%s_1.jpg' % name, quality=95)
