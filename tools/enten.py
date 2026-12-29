# Enten, die wirklich schwimmen (Wunsch des Nutzers 29.12.2026): nimmt die gemalten Enten aus dem Auwald-Bild,
# legt sie als assets/tiere/ente_1..3.png ab und sucht im Bild jedes Teichs das freie Wasser. Daraus werden
# Schwimmpunkte mit Nachbarn (scripts/EntenWege.gd). Nach einem neuen Bild: ENTEN neu ablesen (oder leeren) und laufen lassen.
# Aufruf: python tools/enten.py [Ordner fuer Kontrollbilder]
import sys
from pathlib import Path
import cv2
import numpy as np

W = Path(__file__).resolve().parent.parent
AUWALD = W / "assets/gebaeude/auwald_1.png"
# x, y, breit, hoch der gemalten Enten im Auwald-Bild
ENTEN = [(228, 270, 26, 18), (251, 260, 24, 14), (497, 290, 28, 17), (529, 280, 25, 18), (338, 368, 25, 19), (354, 388, 24, 17)]
VORBILD = [2, 3, 4]          # diese schauen nach links und werden zu ente_1..3
TEICHE = {"auwald": AUWALD, "froschteich": W / "assets/gebaeude/froschteich_1.png",
          "see": W / "assets/landschaft/see.png", "teich": W / "assets/landschaft/teich.png"}
# Hier steht Schilf im Wasser: dort schwimmen sie nicht durch (Anteile links, oben, rechts, unten)
SCHILF = {"auwald": [(0.30, 0.70, 0.45, 0.90)], "froschteich": [(0.42, 0.61, 0.54, 0.78)], "teich": [(0.60, 0.54, 0.74, 0.80)], "see": []}
RAND = {"auwald": 5, "froschteich": 6, "see": 12, "teich": 11}   # so viele Pixel bleiben sie vom Ufer weg (bei 768 Breite)


def lies(p):
    return cv2.imdecode(np.fromfile(str(p), np.uint8), cv2.IMREAD_UNCHANGED)


def schreib(p, b):
    cv2.imencode(".png", b)[1].tofile(str(p))


def ente(bild, k):
    x, y, b, h = k
    t = cv2.resize(bild[y:y + h, x:x + b], None, fx=4, fy=4, interpolation=cv2.INTER_CUBIC)
    hsv = cv2.cvtColor(t[:, :, :3], cv2.COLOR_BGR2HSV)
    # Wasser ist blaugruen; Umriss dunkel, Koerper braun
    fest = ((t[:, :, :3].max(axis=2) < 120) | (t[:, :, 2].astype(int) > t[:, :, 0].astype(int) + 8)).astype(np.uint8)
    fest = cv2.morphologyEx(fest, cv2.MORPH_CLOSE, np.ones((5, 5), np.uint8))
    n, m, st, _ = cv2.connectedComponentsWithStats(fest)
    fest = (m == 1 + np.argmax(st[1:, cv2.CC_STAT_AREA])).astype(np.uint8)
    u, _ = cv2.findContours(fest, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)
    a = np.zeros(fest.shape, np.uint8)
    cv2.drawContours(a, u, -1, 255, -1)
    a = cv2.GaussianBlur(cv2.erode(a, np.ones((3, 3), np.uint8)), (3, 3), 0)
    y0, x0 = np.argwhere(a > 20).min(axis=0)
    y1, x1 = np.argwhere(a > 20).max(axis=0) + 1
    return np.dstack([t[:, :, :3], a])[y0:y1, x0:x1]


def wasser(b, rand):
    hsv = cv2.cvtColor(b[:, :, :3], cv2.COLOR_BGR2HSV)
    f = ((hsv[:, :, 0] > 74) & (hsv[:, :, 0] < 115) & (hsv[:, :, 1] > 28) & (hsv[:, :, 2] > 95) & (b[:, :, 3] > 250)).astype(np.uint8)
    f = cv2.morphologyEx(f, cv2.MORPH_CLOSE, np.ones((7, 7), np.uint8))
    n = max(3, int(rand * b.shape[1] / 768))
    return cv2.erode(f, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (2 * n + 1, 2 * n + 1)))


def netz(f):
    h, b = f.shape
    p = [(x, y) for y in range(0, h, max(4, b // 70)) for x in range(0, b, max(4, b // 70)) if f[y, x]]
    l = []
    weit = b * 0.05
    for q in p:
        if all(np.hypot(q[0] - r[0], (q[1] - r[1]) * 1.6) > weit for r in l):
            l.append(q)
    frei = lambda p, q: all(f[int(round(p[1] + (q[1] - p[1]) * i / 30)), int(round(p[0] + (q[0] - p[0]) * i / 30))] for i in range(31))
    nb = [[j for j in range(len(l)) if j != i and np.hypot(l[i][0] - l[j][0], l[i][1] - l[j][1]) < weit * 2.6 and frei(l[i], l[j])] for i in range(len(l))]
    da = [i for i in range(len(l)) if nb[i]]          # einzelne Punkte ohne Nachbarn weg
    neu = {i: n for n, i in enumerate(da)}
    return [(l[i][0] / b, l[i][1] / h) for i in da], [[neu[j] for j in nb[i]] for i in da]


au = lies(AUWALD)
if not (W / "assets/tiere/ente_1.png").exists():
    for nr, i in enumerate(VORBILD, 1):
        schreib(W / ("assets/tiere/ente_%d.png" % nr), ente(au, ENTEN[i]))
    m = np.zeros(au.shape[:2], np.uint8)
    for x, y, b, h in ENTEN:
        m[y - 1:y + h + 1, x - 1:x + b + 1] = 255
    au = np.dstack([cv2.inpaint(au[:, :, :3], m, 5, cv2.INPAINT_TELEA), au[:, :, 3]])
    schreib(AUWALD, au)
aus = "extends RefCounted\n# Erzeugt von tools/enten.py, nicht von Hand aendern: Schwimmpunkte im Bild (Anteil an Breite und Hoehe) und ihre Nachbarn\n\nconst WEGE := {\n"
for id_, pfad in TEICHE.items():
    b = lies(pfad)
    f = wasser(b, RAND[id_])
    for l, o, r, u in SCHILF[id_]:
        f[int(o * f.shape[0]):int(u * f.shape[0]), int(l * f.shape[1]):int(r * f.shape[1])] = 0
    p, nb = netz(f)
    aus += '\t"%s": [[%s], %s],\n' % (id_, ", ".join("Vector2(%.3f, %.3f)" % q for q in p), nb)
    print(id_, len(p), "Punkte")
    if len(sys.argv) > 1:
        k = b[:, :, :3].copy()
        for i, q in enumerate(p):
            a = (int(q[0] * b.shape[1]), int(q[1] * b.shape[0]))
            for j in nb[i]:
                cv2.line(k, a, (int(p[j][0] * b.shape[1]), int(p[j][1] * b.shape[0])), (0, 0, 255), 1)
            cv2.circle(k, a, 3, (0, 255, 255), -1)
        schreib(Path(sys.argv[1]) / ("ente_%s.png" % id_), k)
(W / "scripts/EntenWege.gd").write_text(aus + "}\n", encoding="utf-8")
