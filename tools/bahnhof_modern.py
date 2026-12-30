# Moderner Bahnhof am grossen Gleis: teilt sbahn_1.png in den hinteren Bahnsteig und den vorderen Teil mit dem Haus.
# Gemalter Zug, Gleise, Masten und Draehte kommen weg, dazwischen fahren die echten Zuege (TileWorld, Bahn.gd).
# Nach einem neuen Bild die Punkte neu ablesen und TileWorld.BAHNHOF_SCHUB pruefen. Braucht opencv-python.
from pathlib import Path
import cv2
import numpy as np
from PIL import Image, ImageDraw

O = Path(__file__).resolve().parent.parent / "assets/gebaeude"
F = 4
b = np.array(Image.open(O / "sbahn_1.png").convert("RGBA"))
H, W = b.shape[:2]


def flaeche(*ecken):
    m = Image.new("L", (W * F, H * F), 0)
    for e in ecken:
        ImageDraw.Draw(m).polygon([(x * F, y * F) for x, y in e], fill=255)
    return np.array(m.resize((W, H), Image.LANCZOS))


def strich(punkte, breite):
    m = Image.new("L", (W, H), 0)
    ImageDraw.Draw(m).line(punkte, fill=255, width=breite)
    return np.array(m)


def weg(m):   # durchsichtig
    b[..., 3] = (b[..., 3].astype(int) * (255 - m.astype(int)) // 255).astype(np.uint8)


def fuellen(m, deckend=True):   # aus der Umgebung ergaenzen
    m = (m > 60).astype(np.uint8) * 255
    b[..., :3] = cv2.inpaint(b[..., :3].copy(), m, 4, cv2.INPAINT_TELEA)
    if deckend:
        b[..., 3][m > 0] = 255


def kopie(m, dx, dy):   # dieselbe Stelle weiter hinten am Bahnsteig
    q = np.roll(b, (-dy, -dx), (0, 1))
    b[m > 60] = q[m > 60]


def male(ecken, probe):   # glatte Farbe von einer Stelle daneben
    m = flaeche(ecken)[..., None] / 255.0
    x, y = probe
    farbe = np.median(b[y - 2:y + 3, x - 2:x + 3, :3].reshape(-1, 3), axis=0)
    b[..., :3] = (b[..., :3] * (1 - m) + farbe * m).astype(np.uint8)
    b[..., 3] = np.maximum(b[..., 3], (m[..., 0] * 255).astype(np.uint8))


# Masten und Draehte ueber dem Himmel
lampe = flaeche([(433, 68), (452, 78), (451, 83), (445, 83), (446, 123), (437, 123), (439, 80)])
himmel = flaeche([(372, 0), (640, 0), (640, 206), (608, 191), (590, 181), (588, 150), (520, 134), (491, 119), (470, 106), (425, 80), (412, 78), (376, 95), (366, 86), (360, 76)],
                 [(62, 150), (122, 150), (127, 205), (128, 214), (100, 229), (84, 237), (66, 246)])
weg(np.where(lampe > 60, 0, himmel).astype(np.uint8))
# Draehte: laengs vom Bahnsteig ist alles gleich, also ein Stueck weiter hinten abmalen
kopie(strich([(127, 216), (129, 248)], 7), -14, 8)
kopie(strich([(104, 226), (128, 239), (142, 248), (160, 260), (180, 270), (210, 286)], 8), 18, -10)
kopie(strich([(172, 243), (180, 248), (200, 260), (228, 273)], 8), 18, -10)
male([(388, 90), (410, 80), (410, 103), (396, 105), (388, 103)], (416, 88))       # Fuss des hinteren Mastes
male([(405, 100), (408, 100), (408, 105), (396, 106)], (420, 105))
male([(390, 131), (409, 122), (410, 142), (390, 142)], (420, 125))
male([(448, 95), (478, 113), (474, 119), (462, 122), (448, 114)], (430, 105))     # Rest eines Schilds
male([(66, 247), (84, 238), (94, 233), (94, 268), (66, 283)], (102, 238))        # linker Mast
kopie(flaeche([(66, 280), (94, 265), (94, 294), (66, 296)]), 42, -23)
male([(586, 187), (592, 184), (612, 195), (612, 209), (600, 215), (586, 219)], (578, 203))   # rechter Mast
kopie(flaeche([(259, 340), (287, 340), (287, 380), (259, 380)]), 34, -19)         # vorderer Mast
male([(258, 379), (289, 379), (289, 391), (273, 399), (258, 400)], (240, 395))
# kleine Loecher im Glasdach
dach = flaeche([(127, 206), (355, 83), (378, 100), (150, 226)])
fuellen(np.where((dach > 200) & (b[..., 3] < 200), 255, 0).astype(np.uint8))

hinten = flaeche([(0, 0), (640, 0), (640, 60), (491, 127), (400, 178), (300, 234.5), (200, 290.5), (110, 339), (0, 400)])
vorn = flaeche([(212, 390), (262, 363), (340, 320), (410, 280.5), (590, 183), (766, 120), (766, 505), (0, 505), (150, 420)],
               [(410, 279), (438, 269), (458, 256), (479, 221), (500, 231), (553, 206), (586, 246), (586, 310), (410, 310)])
RUECK = (-23, -13)   # ein Gleis statt zwei: der vordere Teil rueckt heran
for name, m, (dx, dy) in [("hinten", hinten, (0, 0)), ("gleis", vorn, RUECK)]:
    t = b.copy()
    t[..., 3] = (t[..., 3].astype(int) * m.astype(int) // 255).astype(np.uint8)
    z = np.zeros_like(t)
    z[max(dy, 0):H + min(dy, 0), max(dx, 0):W + min(dx, 0)] = t[max(-dy, 0):H + min(-dy, 0), max(-dx, 0):W + min(-dx, 0)]
    Image.fromarray(z).save(O / ("sbahn_%s_1.png" % name))
