"""Weiche Uebergaenge: Gebaeude sollen ohne Kante in Wiese, Fels und Wasser uebergehen (Wunsch des Nutzers 25.12.2026).

Die gemalten Bilder haben unten eine Platte (Erdkante) und schnurgerade Raender. Dieses Werkzeug
- schneidet die Platte weg,
- laesst den Boden am Rand unregelmaessig auslaufen: Rasen breit, Pflaster, Wege und Zaeune nur ganz knapp,
- entfernt weisse Reste vom Hintergrund zwischen den Zaunlatten an der Rueckseite.
Die Bildgroesse bleibt gleich. Weil das Spiel die Lage bisher am Bildrand gemessen hat, stehen die Masse
(Plattendicke und Hoehenfaktor) jetzt fest in scripts/KantenDaten.gd.

Erledigte Bilder tragen eine Marke in der PNG-Datei und werden nicht noch einmal bearbeitet.
Aufruf (im Projektordner):  python tools/uebergaenge.py            alles, was noch fehlt
                            python tools/uebergaenge.py --probe X  Bild X nur nach X/ schreiben, nichts aendern
Laeuft am Ende von gebaeude_freistellen.py automatisch mit.
"""
import re
import sys
import zlib
from multiprocessing import Pool
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter
from PIL.PngImagePlugin import PngInfo

ROOT = Path(__file__).resolve().parent.parent
DATEN = ROOT / "scripts" / "KantenDaten.gd"
MARKE = "uebergang"
LAND = ["dorf_haus", "dorf_haus2", "dorf_haus3", "teich", "see", "felsen", "bauernhof_felder", "berg", "baum_laub", "baum_nadel", "wald"]
IM_FLUSS = {"kleinwasser_1", "flusskraft_1", "offshore_1"}
NICHT = {"anlegestelle_1"}          # Steg auf Pfaehlen, hat keinen Boden
# Plattendicke in Pixeln, wo der Bildrand sie nicht zeigt (Hecke, Mauer oder Halme an der Ecke)
PLATTE = {"heckenacker_1": 27, "bluehwiese_1": 24, "fabrikwerk_1": 6, "fabrikwerk_4": 14, "getreidefeld_1": 26, "flusskraft_1": 48}
RASEN_BREIT = 58                     # so weit laeuft Rasen aus (Pixel bei 768 Breite)
KNAPP = 7                            # alles andere


def messen(a):
    """Dieselben Masse wie bisher im Spiel (TileWorld._kantendicke und _hoehen_faktor)"""
    al = a[..., 3] > 10
    h, w = al.shape
    dicken = []
    for x in (3, w - 4):
        y = np.nonzero(al[:, x])[0]
        dicken.append(int(y[-1] - y[0]) if len(y) else 0)
    faktor = 1.0
    y = np.nonzero(al[:, 3])[0]
    if len(y):
        halb = h - max(dicken) - float(y[0])
        if halb > 10:
            faktor = min(1.05, max(0.8, (w / 4) / halb))
    return max(dicken), faktor, min(dicken)


def rauschen(w, stufe, saat):
    r = np.random.default_rng(saat)
    n = int(w / stufe) + 3
    p = r.random(n)
    x = np.arange(w) / stufe
    i = x.astype(int)
    f = x - i
    f = f * f * (3 - 2 * f)
    return p[i] * (1 - f) + p[i + 1] * f


def glatt(t):
    t = np.clip(t, 0, 1)
    return t * t * (3 - 2 * t)


def weiche_maske(m, r):
    return np.asarray(Image.fromarray((m * 255).astype(np.uint8), "L").filter(ImageFilter.GaussianBlur(r))) / 255.0


def weisse_reste(a, hinten):
    """Hintergrund-Weiss an der hinteren Grundstueckskante (Durchblicke im Zaun). Von aussen nach innen: ein Fleck
    zaehlt nur, wenn er ans Durchsichtige oder an einen schon entfernten Fleck grenzt. Gemaltes Weiss (Dach, Tank,
    Wand) ist etwas dunkler als der Hintergrund und bleibt."""
    h, w = a.shape[:2]
    rgb = a[..., :3].astype(int)
    yy = np.arange(h)[:, None]
    zone = (yy < hinten[None] + 0.035 * w) & (yy > hinten[None] - 0.10 * w)
    rein = (rgb.min(2) >= 226) & (rgb.max(2) - rgb.min(2) < 16) & (a[..., 3] > 0) & zone
    besucht = np.zeros((h, w), bool)
    flecken = []
    for sy, sx in zip(*np.nonzero(rein)):
        if besucht[sy, sx]:
            continue
        g = [(sy, sx)]
        besucht[sy, sx] = True
        i = 0
        while i < len(g):
            y, x = g[i]
            i += 1
            for ny, nx in ((y - 1, x), (y + 1, x), (y, x - 1), (y, x + 1)):
                if 0 <= ny < h and 0 <= nx < w and rein[ny, nx] and not besucht[ny, nx]:
                    besucht[ny, nx] = True
                    g.append((ny, nx))
        ys, xs = np.array(g).T
        hell = rgb[ys, xs].min(1).mean()
        if len(g) <= 2500 and hell >= (246 if len(g) >= 40 else 236):
            flecken.append((ys, xs))
    leer = a[..., 3] < 60
    weg = np.zeros((h, w), bool)
    for _ in range(12):
        nah = np.asarray(Image.fromarray(((leer | weg) * 255).astype(np.uint8), "L").filter(ImageFilter.MaxFilter(17))) > 0
        rest = []
        for ys, xs in flecken:
            if nah[ys, xs].any():
                weg[ys, xs] = True
            else:
                rest.append((ys, xs))
        if len(rest) == len(flecken):
            break
        flecken = rest
    gross = np.asarray(Image.fromarray((weg * 255).astype(np.uint8), "L").filter(ImageFilter.MaxFilter(3))) > 0
    return weg | (gross & (rgb.min(2) > 190))


def maske(a, name):
    """Durchlaessigkeit 0..1 je Pixel"""
    h, w = a.shape[:2]
    s = w / 768.0
    al = a[..., 3] > 10
    dick, faktor, duenn = messen(a)
    platte = PLATTE.get(name, duenn if duenn <= 45 else 6) + 2
    xs = np.arange(w)
    mitte = (w - 1) / 2
    schraeg = 1 - np.abs(xs - mitte) / (w / 2)
    # vordere Kante: Unterseite des Bildes, geglaettet; hintere Kante: gespiegelt an der linken/rechten Ecke
    unten = np.full(w, -1.0)
    for x in xs:
        y = np.nonzero(al[:, x])[0]
        if len(y):
            unten[x] = y[-1]
    tief = float(np.nonzero(al.any(1))[0][-1])
    # Kante als Gerade durch die Unterseite (Halme und Ausreisser zaehlen nicht)
    def kante(von, bis):
        x = np.arange(int(w * von), int(w * bis))
        x = x[unten[x] >= 0]
        for _ in range(4):
            k = np.polyfit(x, unten[x], 1)
            ab = unten[x] - np.polyval(k, x)
            x = x[np.abs(ab) <= max(2.5, 1.5 * np.median(np.abs(ab)))]
        return k
    links, rechts = kante(0.03, 0.46), kante(0.54, 0.97)
    gerade = np.where(xs < mitte, np.polyval(links, xs), np.polyval(rechts, xs))
    ecke = (np.polyval(links, 0) + np.polyval(rechts, w - 1)) / 2
    unten = np.where(np.abs(unten - gerade) < 9 * s, unten, gerade)
    vorn = unten - platte
    hinten = ecke - platte - (tief - ecke) * schraeg
    yy = np.arange(h)[:, None].astype(float)
    saat = zlib.crc32(name.encode())
    n1, n2, n3 = rauschen(w, 34 * s, saat), rauschen(w, 11 * s, saat + 1), rauschen(w, 4 * s, saat + 2)
    zack = 0.55 * n1 + 0.3 * n2 + 0.15 * n3
    # Rasen: hell und gelbgruen (Hecken und Baeume sind dunkler)
    rgb = a[..., :3].astype(int)
    R, G, B = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    rasen = weiche_maske((G >= R - 12) & (G > B + 22) & (rgb.max(2) > 150) & al, 5 * s)
    rasen = glatt((rasen - 0.45) / 0.35)
    if name in IM_FLUSS:   # gemaltes Wasser laeuft genauso weich in den Fluss aus wie Rasen in die Wiese
        nass = weiche_maske((B > R + 8) & (G > R + 4) & al, 5 * s)
        rasen = np.maximum(rasen, glatt((nass - 0.35) / 0.35))
    v = vorn[None] - yy
    knapp = glatt((v - 5 * s * zack[None]) / (KNAPP * s))
    breit = glatt((v - 14 * s * zack[None]) / (RASEN_BREIT * s * (0.6 + 0.6 * n1[None])))
    m = knapp * (1 - rasen) + np.minimum(knapp, breit) * rasen
    # Rueckseite: nur dort, wo der Boden selbst der obere Rand ist (nichts steht davor oder dahinter)
    oben = np.array([np.nonzero(al[:, x])[0][0] if al[:, x].any() else -99 for x in xs], dtype=float)
    frei_ = (np.abs(oben - hinten) < 11 * s).astype(float)
    r = int(7 * s)
    fenster = np.ones(2 * r + 1) / (2 * r + 1)
    frei_ = glatt((np.convolve(np.pad(frei_, r, mode="edge"), fenster, "valid") - 0.35) / 0.5)   # ohne Streifen
    d = yy - np.maximum(oben, hinten - 11 * s)[None]
    k = glatt((d - 4 * s * zack[None]) / (5 * s))
    b = glatt((d - 12 * s * zack[None]) / (RASEN_BREIT * s * (0.5 + 0.5 * n1[None])))
    f = k * (1 - rasen) + np.minimum(k, b) * rasen
    m *= 1 - frei_[None] * (1 - f)
    if (name not in IM_FLUSS or name == "kleinwasser_1") and name != "vergnuegungspark_1":   # im Fluss ist Weiss Schaum, im Park sind es die Stuetzen vom Riesenrad
        m[weisse_reste(a, hinten)] = 0
    return m


def ohne_linien(a, winkel=(0.42, 0.72)):
    """Entfernt die duennen Hilfslinien (Kachelraster), die Gemini schraeg ueber Berg, Teich und See gezogen hat."""
    h, w = a.shape[:2]
    rgb = a[..., :3].astype(float)
    grau = rgb.mean(2)
    nachbar = np.minimum(np.roll(grau, 4, 0), np.roll(grau, -4, 0))
    dunkel = np.clip(nachbar - np.minimum(grau, np.minimum(np.roll(grau, 1, 0), np.roll(grau, -1, 0))), 0, 25) * (a[..., 3] > 200)
    xs = np.arange(w)
    linien = []
    werte = []
    for vz in (1, -1):
        for st in np.arange(winkel[0], winkel[1], 0.004):
            for c in range(-int(w * 0.8), h + int(w * 0.8), 2):
                y = (c + vz * st * xs).astype(int)
                ok = (y > 6) & (y < h - 6)
                if ok.sum() > 150:
                    v = dunkel[y[ok], xs[ok]]
                    da = a[y[ok], xs[ok], 3] > 200
                    if da.sum() > 150:
                        werte.append(((v[da] > 5).mean() * da.sum() ** 0.5, (v[da] > 5).mean(), vz * st, c))
    werte.sort(reverse=True)
    for _, anteil, st, c in werte:
        if anteil < 0.5 or len(linien) >= 14:
            break
        if all(abs((c + st * w / 2) - (c2 + s2 * w / 2)) > 8 or st * s2 < 0 for s2, c2 in linien):
            linien.append((st, c))
    aus = rgb.copy()
    for st, c in linien:
        for x in xs:
            y = c + st * x
            z = [int(round(y)) + d for d in range(-3, 4)]
            if z[0] < 5 or z[-1] >= h - 5:
                continue
            m = min(z[1:6], key=lambda q: grau[q, x])     # die Linie selbst, leicht verwackelt
            for q in (m - 1, m, m + 1):
                f = (q - (m - 3)) / 6
                aus[q, x] = rgb[m - 3, x] * (1 - f) + rgb[m + 3, x] * f
    print(len(linien), "Hilfslinien entfernt", [(round(s_, 3), c_) for s_, c_ in linien])
    b = a.copy()
    b[..., :3] = aus.round().astype(np.uint8)
    return b


def berg_maske(a):
    """Fuss des Bergs laeuft in die Wiese aus, dazu weisse Reste hinter den Tannen weg"""
    al = Image.fromarray(((a[..., 3] > 10) * 255).astype(np.uint8), "L")
    abstand = np.zeros(a.shape[:2])
    for _ in range(44):
        abstand += np.asarray(al) > 0
        al = al.filter(ImageFilter.MinFilter(3))
    rgb = a[..., :3].astype(int)
    boden = weiche_maske((rgb[..., 1] > rgb[..., 2] + 28) & (rgb.max(2) > 95), 4)
    boden = glatt((boden - 0.4) / 0.35)
    w = a.shape[1]
    weit = glatt((abstand - 14 * rauschen(w, 11, 5)[None]) / (28 * (0.5 + 0.5 * rauschen(w, 40, 6)[None])))
    unten = np.clip((np.arange(a.shape[0]) - 198) / 8.0, 0, 1)[:, None]   # nur der Fuss, nicht die Wiesen oben
    m = 1 - boden * (1 - weit) * unten
    voll = Image.fromarray(((a[..., 3] * m > 40) * 255).astype(np.uint8), "L")   # erst nach dem Ausblenden sind es Striche
    kern = np.asarray(voll.filter(ImageFilter.MinFilter(7)).filter(ImageFilter.MaxFilter(9))) > 0
    duenn = weiche_maske(~kern, 0.8)   # duenne Reste der Rasterlinie seitlich am Hang (kein Rechteck: das schnitt eine Kante)
    for x0, x1 in [(0, 250), (590, 768)]:
        m[198:300, x0:x1] *= 1 - duenn[198:300, x0:x1]
    for x0, y0, x1, y1 in [(186, 146, 226, 172), (512, 106, 560, 142), (584, 183, 626, 226)]:
        z = rgb[y0:y1, x0:x1]
        m[y0:y1, x0:x1][(z.min(2) > 205) & (z.max(2) - z.min(2) < 22)] = 0
    return m


def baum_maske(a, name):
    """Einzelner Baum: Vom Rasen bleibt nur ein weicher runder Fleck um den Stamm, sonst sieht man Karos auf der Wiese."""
    h, w = a.shape[:2]
    rgb = a[..., :3].astype(int)
    platte = messen(a)[0]
    halb = w * 0.288                                    # halbe Hoehe der Raute
    my = h - platte - halb
    yy, xx = np.mgrid[0:h, 0:w].astype(float)
    r = np.hypot((xx - w / 2) / (w / 2), (yy - my) / halb)
    winkel = np.arctan2(yy - my, xx - w / 2)
    r += 0.05 * np.sin(5 * winkel + 1) + 0.03 * np.sin(11 * winkel)
    weich = glatt((0.72 - r) / 0.42)
    krone = my - 0.42 * halb                            # hierueber haengt schon Laub vor dem Rasen
    hell = weiche_maske((rgb.max(2) > 172) & (rgb[..., 2] > 98) & (rgb[..., 0] > rgb[..., 1] - 16), 2.0)
    rasen = np.where(yy > krone, 1.0, glatt((hell - 0.35) / 0.3) * (yy > my - 1.0 * halb))
    m = 1 - rasen * (1 - weich)
    weiss = weiche_maske((rgb.min(2) > 215) & (rgb.max(2) - rgb.min(2) < 22), 1.0) * (yy > my - 1.6 * halb)
    return m * (1 - glatt((weiss - 0.2) / 0.3))


def bearbeite(pfad, name, ziel=None, m=None):
    bild = Image.open(pfad)
    if MARKE in bild.info and ziel is None:
        return None
    a = np.asarray(bild.convert("RGBA")).copy()
    if m is None:
        m = berg_maske(a) if name == "berg" else baum_maske(a, name) if name.startswith("baum_") else maske(a, name)
    mass = messen(a)
    if name == "flusskraft_1":   # das Freistellen hat weissen Schaum mitten im Bild entfernt: wieder fuellen
        loch = a[..., 3] < 60
        loch[:int(a.shape[0] * 0.55)] = False
        for x in range(a.shape[1]):   # nur, was oben und unten von Bild umgeben ist
            y = np.nonzero(a[:, x, 3] > 200)[0]
            loch[:, x] &= (np.arange(a.shape[0]) < (y[-1] if len(y) else 0) - 20) & (np.arange(a.shape[0]) > (y[0] if len(y) else 0))
        a[loch] = (232, 243, 243, 255)
    if m.shape[0] != a.shape[0]:   # aeltere Windrad-Bilder sind unten schon gekuerzt, oben sind sie gleich
        m = np.pad(m, ((0, max(0, a.shape[0] - m.shape[0])), (0, 0)))[:a.shape[0]]
    if name in ("teich", "see", "berg", "wald"):
        a = ohne_linien(a)
    a[..., 3] = (a[..., 3] * m).round().astype(np.uint8)
    info = PngInfo()
    info.add_text(MARKE, "1")
    Image.fromarray(a, "RGBA").save(ziel or pfad, pnginfo=info)
    return m, mass


def daten_lesen():
    if not DATEN.exists():
        return {}
    return {n: (float(d), float(f)) for n, d, f in re.findall(r'"(\w+)": \[([\d.]+), ([\d.]+)\]', DATEN.read_text(encoding="utf-8"))}


def eins(p):
    r = bearbeite(p, p.stem)
    if r is None:
        return None
    m, (dick, faktor, _) = r
    for extra in [ROOT / f"assets/windrad/{p.stem[:-2]}.png", ROOT / f"assets/kirmes/{p.stem[:-2]}.png"]:
        if p.parent.name == "gebaeude" and extra.exists():   # Bilder ohne Fluegel und Gondeln: derselbe Rand
            bearbeite(extra, p.stem, m=m)
    return p.stem, dick, faktor


def probe(auftrag):
    p, ziel = auftrag
    bearbeite(p, p.stem, ziel=ziel / p.name)


def alle_bilder():
    return [p for p in sorted((ROOT / "assets/gebaeude").glob("*.png")) + [ROOT / f"assets/landschaft/{n}.png" for n in LAND] if p.stem not in NICHT]


def main():
    masse = daten_lesen()
    offen = [p for p in alle_bilder() if MARKE not in Image.open(p).info]
    if not offen:
        print("0 Bilder mit weichem Rand")
        return
    with Pool(min(4, len(offen))) as pool:
        for e in pool.map(eins, offen, chunksize=4):
            if e:
                masse[e[0]] = e[1:]
    n = len(offen)
    t = ["extends RefCounted", "# Erzeugt von tools/uebergaenge.py: Bild -> [Plattendicke in Bildpixeln, Hoehenfaktor]", "const MASSE := {"]
    masse["gebirge"] = [0.0, 1.0]   # tools/berg_schneiden.py
    t += [f'\t"{k}": [{d:.1f}, {f:.5f}],' for k, (d, f) in sorted(masse.items())] + ["}", ""]
    DATEN.write_text("\n".join(t), encoding="utf-8", newline="\n")
    print(n, "Bilder mit weichem Rand")


if __name__ == "__main__":
    if len(sys.argv) > 2 and sys.argv[1] == "--probe":
        z = Path(sys.argv[2])
        z.mkdir(parents=True, exist_ok=True)
        namen = sys.argv[3:]
        with Pool(4) as pool:
            pool.map(probe, [(p, z) for p in alle_bilder() if not namen or p.stem in namen], chunksize=4)
    else:
        main()
