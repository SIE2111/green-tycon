# Solarmodule fuer die alten Schulen (Stadt-Projekt "Solardaecher auf Schulen"): schneidet die gemalten Module aus den
# modernen Bildern und legt sie auf das alte Dach. Ergebnis: assets/solardach/<id>.png, so gross wie das Gebaeudebild,
# nur die Module (TileWorld.setze_solardach zeigt es darueber). Nach einem neuen Bild die Punkte neu ablesen.
import os
from PIL import Image, ImageDraw

G = "assets/gebaeude/%s_1.png"
Z = "assets/solardach"


def maske(groesse, ecken):
    m = Image.new("L", (groesse[0] * 4, groesse[1] * 4), 0)
    ImageDraw.Draw(m).polygon([(x * 4 + 2, y * 4 + 2) for x, y in ecken], fill=255)
    return m.resize(groesse, Image.LANCZOS)


def schneide(quelle, ecken):
    b = Image.open(G % quelle).convert("RGBA")
    leer = Image.new("RGBA", b.size, (0, 0, 0, 0))
    leer.paste(b, (0, 0), maske(b.size, ecken))
    return leer


def altschule():   # dasselbe Haus wie altschule_2000: gleiche Stelle
    ziel = Image.new("RGBA", Image.open(G % "altschule").size, (0, 0, 0, 0))
    for e in [[(208, 267), (297, 224), (325, 275), (237, 319)], [(242, 324), (330, 282), (359, 333), (272, 377)],
              [(400, 175), (487, 131), (516, 182), (430, 227)], [(436, 232), (522, 187), (552, 238), (467, 282)]]:
        ziel.alpha_composite(schneide("altschule_2000", e).crop((0, 0) + ziel.size))
    ziel.save(Z + "/altschule.png")


# Flachdach: aufgestaenderte Reihen. orte = linke Ecke jeder Reihe, hinten zuerst
def flach(haus, orte, mass, davor=None):
    reihe = [(226, 82), (250, 55), (331, 96), (310, 123)]
    teil = schneide("schule_2000", reihe).crop((224, 53, 334, 126))
    teil = teil.resize((round(teil.width * mass), round(teil.height * mass)), Image.LANCZOS)
    ziel = Image.new("RGBA", Image.open(G % haus).size, (0, 0, 0, 0))
    for x, y in orte:
        ox, oy = round(x - 2 * mass), round(y - 29 * mass)
        schatten = Image.new("RGBA", ziel.size, (0, 0, 0, 0))   # auf dem Dach hinter der Reihe
        p = [(x + 2, y + 2), (x + 86 * mass, y + 43 * mass), (x + 112 * mass, y + 27 * mass), (x + 105 * mass, y + 14 * mass)]
        schatten.paste((20, 20, 25, 95), (0, 0), maske(ziel.size, p).point(lambda v: v * 95 // 255))
        ziel.alpha_composite(schatten)
        ziel.alpha_composite(teil, (ox, oy))
    if davor:   # Schild vor dem Dach bleibt vorne
        ziel.paste((0, 0, 0, 0), (0, 0), maske(ziel.size, davor))
    ziel.save(Z + "/%s.png" % haus)


os.makedirs(Z, exist_ok=True)
altschule()
flach("schule", [(277, 92), (241, 107), (205, 122)], 0.85, [(196, 188), (450, 80), (450, 130), (196, 236)])
flach("kindergarten", [(307, 90), (268, 107), (229, 124)], 1.1)
