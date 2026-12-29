"""Laesst die Tiere richtig gehen (Wunsch des Nutzers 29.12.2026: sie schoben sich nur ueber die Wiese).
Aus einem gemalten Bild werden 12 Bilder eines Schrittes: Jedes Bein steht auf, schiebt nach hinten und schwingt gehoben nach vorne.
Ergebnis: assets/tiere/gang/<name>.png (4 x 3 Felder) und scripts/GangDaten.gd.
Nach einem neuen Tierbild hier die Beine neu ablesen: [x von, x bis, y ab dem das Bein frei ist, Takt, hinten]; danach
    python tools/tier_gang.py
"""
import os
import numpy as np
from PIL import Image

N, SPALTEN = 12, 4
BREIT = 200          # so breit ist das Tier hoechstens in einem Feld
STEHT = 0.6          # so lange steht ein Fuss auf dem Boden
WEITE = 0.42         # Schrittweite je Beinlaenge
HEBEN = 0.2

HN, VN, HF, VF = 0.0, 0.25, 0.5, 0.75   # hinten nah, vorne nah, hinten fern, vorne fern
TIERE = {
    "tiere/reh_2": [(0, 31, 90, HN, 0), (32, 67, 90, HF, 1), (82, 101, 92, VF, 1), (102, 135, 92, VN, 0)],
    "tiere/fuchs_2": [(34, 56, 72, HN, 0), (62, 90, 72, HF, 1), (94, 112, 70, VN, 0), (113, 142, 70, VF, 1)],
    "tiere/igel_2": [(4, 24, 74, HN, 0), (30, 58, 74, HF, 1), (59, 84, 76, VN, 0), (88, 106, 72, VF, 1)],
    "weide/schaf": [(14, 44, 164, HN, 0), (52, 88, 164, HF, 1), (126, 157, 172, VN, 0), (158, 188, 172, VF, 1)],
    "weide/lamm": [(0, 32, 175, HN, 0), (44, 90, 166, HF, 1), (116, 150, 172, VN, 0), (153, 188, 168, VF, 1)],
    "weide/kuh_schwarz": [(16, 44, 145, HN, 0), (54, 90, 150, HF, 1), (126, 157, 146, VN, 0), (158, 188, 146, VF, 1)],
    "weide/kuh_braun": [(16, 44, 145, HN, 0), (54, 90, 150, HF, 1), (126, 157, 146, VN, 0), (158, 188, 146, VF, 1)],
    "weide/kalb": [(18, 46, 150, HN, 0), (52, 93, 142, HF, 1), (120, 153, 150, VN, 0), (154, 190, 146, VF, 1)],
    "weide/pferd": [(19, 47, 172, HN, 0), (50, 90, 168, HF, 1), (130, 155, 168, VN, 0), (156, 188, 168, VF, 1)],
    "weide/ziege": [(14, 44, 184, HN, 0), (52, 86, 190, HF, 1), (118, 148, 184, VN, 0), (149, 175, 184, VF, 1)],
    "weide/schwein": [(8, 44, 146, HN, 0), (52, 90, 143, HF, 1), (124, 157, 146, VN, 0), (160, 194, 143, VF, 1)],
    "weide/huhn": [(66, 90, 204, 0.0, 0), (108, 130, 200, 0.5, 1)],
    "weide/hahn": [(108, 128, 208, 0.0, 0), (142, 162, 203, 0.5, 1)],
}


def bein_maske(a, x0, x1, y0):
    """Alles, was unter y0 mit dem Beinansatz zusammenhaengt."""
    h, w = a.shape
    da = np.zeros((h, w), bool)
    reihe = [(y0, x) for x in range(x0, min(x1, w)) if a[y0, x] > 0]
    for p in reihe:
        da[p] = True
    while reihe:
        y, x = reihe.pop()
        for v, u in ((y + 1, x), (y - 1, x), (y, x + 1), (y, x - 1)):
            if y0 <= v < h and 0 <= u < w and a[v, u] > 0 and not da[v, u]:
                da[v, u] = True
                reihe.append((v, u))
    return da


def fuss(p, s, l):
    p %= 1.0
    if p < STEHT:
        return s * (1 - 2 * p / STEHT), 0.0
    q = (p - STEHT) / (1 - STEHT)
    return -s * np.cos(np.pi * q), HEBEN * l * np.sin(np.pi * q)


def mische(unten, oben):
    return oben + unten * (1 - oben[..., 3:4])


def main():
    os.makedirs("assets/tiere/gang", exist_ok=True)
    zeilen = []
    for pfad, beine in TIERE.items():
        im = Image.open(f"assets/{pfad}.png").convert("RGBA")
        b = np.asarray(im).astype(float) / 255
        b[..., :3] *= b[..., 3:4]
        h, w = b.shape[:2]
        a = b[..., 3]
        rand = w // 8
        rumpf = np.pad(b, ((0, 0), (rand, rand), (0, 0)))
        teile = []
        for x0, x1, y0, takt, fern in beine:
            m = bein_maske(a, x0, x1, y0)
            t = np.pad(b * m[..., None], ((0, 0), (rand, rand), (0, 0)))
            rumpf[np.pad(m, ((0, 0), (rand, rand)))] = 0
            ys = np.nonzero(m.any(1))[0]
            tief = ys[-1] - y0
            xs = np.arange(w)
            mitte = lambda y: float((xs * a[y] * m[y]).sum() / max(1e-6, (a[y] * m[y]).sum()))
            schief = mitte(ys[0] + int(tief * 0.85)) - mitte(ys[0] + 1)
            teile.append((fern, t, y0, tief, schief, takt))
        laenge = np.mean([t[3] for t in teile])
        s = WEITE * laenge
        felder = []
        for i in range(N):
            bild = np.zeros_like(rumpf)
            nah = []
            for fern, t, y0, tief, schief, takt in teile:
                ziel, hoch = fuss(i / N + takt, s, laenge)
                neu = np.zeros_like(t)
                gx = np.arange(t.shape[1])
                for y in range(y0, y0 + tief + 1):
                    qy = y0 + (y - y0) * tief / max(1.0, tief - hoch)
                    if qy > y0 + tief:
                        break
                    d = (qy - y0) / tief
                    knick = hoch * 0.55 * np.sin(np.pi * d)          # angehoben ist das Bein geknickt
                    dx = (ziel - schief) * d + knick
                    u = min(int(qy), h - 2)
                    f = qy - u
                    zeile = t[u] * (1 - f) + t[u + 1] * f
                    for c in range(4):
                        neu[y, :, c] = np.interp(gx - dx, gx, zeile[:, c], 0, 0)
                if fern:
                    bild = mische(bild, neu)
                else:
                    nah.append(neu)
            bild = mische(bild, rumpf)
            for n in nah:
                bild = mische(bild, n)
            al = np.maximum(bild[..., 3:4], 1e-6)
            bild[..., :3] = bild[..., :3] / al
            felder.append(Image.fromarray((np.clip(bild, 0, 1) * 255).round().astype("uint8"), "RGBA"))
        f = min(1.0, BREIT / w)
        fw, fh = round((w + 2 * rand) * f), round(h * f)
        blatt = Image.new("RGBA", (fw * SPALTEN, (fh + 4) * (N // SPALTEN)))
        for i, feld in enumerate(felder):
            if f < 1:
                feld = feld.resize((fw, fh), Image.LANCZOS)
            blatt.paste(feld, (i % SPALTEN * fw, i // SPALTEN * (fh + 4)))
        name = pfad.split("/")[1]
        blatt.save(f"assets/tiere/gang/{name}.png")
        zeilen.append(f'\t"{name}": [{fw}, {fh}, {rand / w:.4f}, {2 * s / STEHT / w:.4f}],')
        print(name, blatt.size)
    with open("scripts/GangDaten.gd", "w", encoding="utf-8", newline="\n") as d:
        d.write("extends RefCounted\n# Erzeugt von tools/tier_gang.py, nicht von Hand aendern.\n"
                "# Name -> [Feld breit, Feld hoch, Rand links und rechts, Weg je Schritt], Rand und Weg als Anteil der Tierbreite\n"
                "const MASSE := {\n" + "\n".join(zeilen) + "\n}\n")


if __name__ == "__main__":
    main()
