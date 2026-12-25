"""Biegt die springenden Fische aus Bogen F1 gerade -> assets/fluss/<id>_gerade.png (Kopf rechts).

Zum Messen und Erkennen im Angelspiel muss der Fisch flach liegen. WIRBEL ist die Mittellinie vom Maul bis zur
Schwanzspitze (Bogen auf 2000 Punkte Breite gerechnet, von Hand abgelesen; bei einem neuen Bogen neu ablesen).
"""
from pathlib import Path

import numpy as np
from PIL import Image, ImageChops, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
# id -> [halbe Hoehe oben, unten, Punkte]
WIRBEL = {
    "forelle": [125, 110, [(495, 232), (440, 238), (380, 245), (320, 257), (260, 272), (205, 297), (155, 330), (115, 372), (112, 412), (145, 440), (212, 468)]],
    "aesche": [160, 115, [(967, 238), (870, 250), (790, 260), (690, 287), (620, 325), (580, 378), (585, 415), (612, 440), (682, 470)]],
    "barbe": [125, 110, [(1454, 237), (1380, 243), (1290, 253), (1200, 276), (1120, 318), (1070, 375), (1065, 410), (1082, 440), (1146, 475)]],
    "lachs": [125, 110, [(1940, 230), (1860, 238), (1780, 255), (1690, 280), (1600, 315), (1550, 360), (1540, 400), (1567, 435), (1662, 468)]],
    "hecht": [90, 110, [(503, 700), (420, 708), (340, 723), (250, 755), (160, 800), (112, 850), (122, 900), (172, 925), (270, 938)]],
    "barsch": [165, 130, [(967, 742), (880, 748), (800, 756), (720, 772), (650, 808), (600, 860), (588, 900), (612, 932), (700, 962)]],
    "rotauge": [130, 135, [(1457, 783), (1370, 788), (1260, 810), (1160, 835), (1100, 855), (1025, 873)]],
    "aal": [48, 48, [(1941, 762), (1870, 772), (1800, 800), (1730, 850), (1660, 882), (1590, 893), (1548, 872), (1541, 842), (1575, 805), (1635, 785), (1660, 748), (1620, 723), (1550, 720)]],
}
SCHMAL = {"aal": [(0, 48), (0.42, 44), (0.6, 28), (0.8, 24), (1, 21)]}
# Was beim Geradebiegen in der engen Kehre doppelt erscheint: Vielecke im fertigen Bild (512 breit)
SCHNITT = {
    "forelle": [[(74, 97), (78, 70), (96, 70), (103, 97)]],
    "aesche": [[(76, 108), (76, 85), (92, 88), (97, 109)], [(60, 150), (108, 143), (112, 172), (100, 195), (60, 195)]],
    "barbe": [[(70, 99), (70, 78), (80, 82), (90, 99)], [(55, 140), (108, 133), (118, 162), (60, 172)]],
    "lachs": [[(78, 97), (82, 78), (96, 80), (104, 99)], [(75, 150), (112, 150), (112, 200), (0, 200), (0, 172)]],
    "barsch": [[(0, 200), (25, 196), (45, 180), (110, 179), (150, 175), (160, 203), (160, 262), (0, 262)]],
    "hecht": [[(82, 57), (82, 20), (105, 20), (121, 52), (100, 57)], [(78, 96), (95, 98), (110, 101), (198, 101), (198, 128), (78, 128)]],
}
DICHTE = 1.6   # Bildpunkte je Punkt im 2000er Bogen


def kurve(p):
    p = np.array(p, float)
    e = np.vstack([2 * p[0] - p[1], p, 2 * p[-1] - p[-2]])
    aus = []
    for i in range(1, len(e) - 2):
        for t in np.linspace(0, 1, 60, endpoint=False):
            aus.append(0.5 * (2 * e[i] + (e[i + 1] - e[i - 1]) * t + (2 * e[i - 1] - 5 * e[i] + 4 * e[i + 1] - e[i + 2]) * t * t
                              + (3 * e[i] - e[i - 1] - 3 * e[i + 1] + e[i + 2]) * t ** 3))
    aus = np.array(aus + [p[-1]])
    s = np.r_[0, np.cumsum(np.hypot(*np.diff(aus, axis=0).T))]
    q = np.arange(0, s[-1], 1 / DICHTE)
    return np.c_[np.interp(q, s, aus[:, 0]), np.interp(q, s, aus[:, 1])]


def main():
    q = [p for p in (ROOT / "assets/bogen_roh").glob("bogen_F1.*") if p.suffix != ".import"][0]
    c = np.asarray(Image.open(q).convert("RGB")).astype(float)
    f = c.shape[1] / 2000
    grund = np.median(c[:60, :60].reshape(-1, 3), axis=0)
    pink = np.minimum(c[..., 0], c[..., 2]) - c[..., 1]
    voll = min(grund[0], grund[2]) - grund[1]
    a = 1 - np.clip((pink - 25) / (voll - 25), 0, 1)
    rgb = np.clip((c - (1 - a[..., None]) * grund) / np.maximum(a[..., None], 0.15), 0, 255)
    b = np.dstack([rgb, a * 255])
    for name, (oben, unten, punkte) in WIRBEL.items():
        k = kurve(punkte)
        t = np.gradient(k, axis=0)
        kern = np.exp(-np.linspace(-2, 2, 61) ** 2)
        kern /= kern.sum()
        t = np.c_[np.convolve(np.pad(t[:, 0], 30, "edge"), kern, "valid"), np.convolve(np.pad(t[:, 1], 30, "edge"), kern, "valid")]
        t /= np.hypot(*t.T)[:, None]
        n = np.c_[-t[:, 1], t[:, 0]]      # Fahrt nach links: zeigt im Bild nach oben
        v = np.arange(-oben, unten, 1 / DICHTE)
        V = v[:, None]
        X, Y = k[None, :, 0] - n[None, :, 0] * V, k[None, :, 1] - n[None, :, 1] * V
        x, y = X * f, Y * f
        x0, y0 = np.clip(np.floor(x).astype(int), 0, c.shape[1] - 2), np.clip(np.floor(y).astype(int), 0, c.shape[0] - 2)
        fx, fy = (x - x0)[..., None], (y - y0)[..., None]
        bild = (b[y0, x0] * (1 - fx) + b[y0, x0 + 1] * fx) * (1 - fy) + (b[y0 + 1, x0] * (1 - fx) + b[y0 + 1, x0 + 1] * fx) * fy
        rest = np.clip(np.minimum(bild[..., 0], bild[..., 2]) - bild[..., 1], 0, 255) * (bild[..., 3] < 235)   # rosa Saum
        bild[..., 0] -= rest
        bild[..., 2] -= rest
        if name in SCHMAL:   # der Aal wird nach hinten duenner, daneben laege schon die naechste Windung
            grenze = np.interp(np.linspace(0, 1, len(k)), *zip(*SCHMAL[name]))
            bild[..., 3][np.abs(V) > grenze[None]] = 0
        aus = Image.fromarray(np.clip(bild, 0, 255).round().astype(np.uint8), "RGBA").transpose(Image.Transpose.FLIP_LEFT_RIGHT)
        aus = nur_fisch(aus)
        aus.thumbnail((512, 512), Image.Resampling.LANCZOS)
        for v in SCHNITT.get(name, []):
            z = Image.new("L", (aus.width * 4, aus.height * 4), 255)
            ImageDraw.Draw(z).polygon([(x * 4, y * 4) for x, y in v], fill=0)
            aus.putalpha(ImageChops.multiply(aus.getchannel("A"), z.resize(aus.size, Image.Resampling.LANCZOS)))
        aus = aus.crop(aus.getbbox())
        aus.save(ROOT / f"assets/fluss/{name}_gerade.png")
        print(name, aus.size)


def nur_fisch(bild):
    """Lose Stuecke weg, dann knapp zuschneiden"""
    from weide_schneiden import teile
    a = np.array(bild)
    g = max(teile(a[..., 3] > 90), key=len)
    m = np.zeros(a.shape[:2], bool)
    m[g[:, 0], g[:, 1]] = True
    nah = m.copy()
    for d in ((0, 1), (0, -1), (1, 0), (-1, 0)):
        nah |= np.roll(m, d, (0, 1))
    a[~nah] = 0
    b = Image.fromarray(a)
    return b.crop(b.getbbox())


if __name__ == "__main__":
    main()
