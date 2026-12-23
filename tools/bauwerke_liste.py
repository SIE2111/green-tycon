"""Metadaten aller Bauwerke aus dem Spielcode lesen und als Listen schreiben.

Ergebnis: docs/bauwerke.md (zum Lesen) und docs/bauwerke.csv (fuer Excel).
Nach jeder Aenderung an den Bauwerken neu aufrufen:  python tools/bauwerke_liste.py
"""
import csv
import math
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MAP = (ROOT / "scripts/BuildingMap.gd").read_text(encoding="utf-8")
KAT = (ROOT / "scripts/BauKatalog.gd").read_text(encoding="utf-8")


def block(text, name):
    return re.search(r"const %s := \{(.*?)\}" % name, text, re.S).group(1)


def zahlen(name):
    return {k: float(v) for k, v in re.findall(r'"(\w+)": ([\d.]+)', block(MAP, name))}


def texte(text, name):
    return dict(re.findall(r'"?(\w+)"?: "(.*?)"', block(text, name)))


BAU = {k: (n, float(p), float(c)) for k, n, p, c in re.findall(r'"(\w+)": \["(.*?)", ([\d.]+), ([\d.]+)\]', block(MAP, "NEW_BUILDINGS"))}
JAHR, GROESSE, GELD, ARBEIT, WOHNEN = (zahlen(n) for n in ("BUILD_YEAR", "BAU_GROESSE", "INCOME", "ARBEIT_TYP", "WOHNPLAETZE"))
BRAUCHT = texte(MAP, "BAU_BRAUCHT")
PRODUKT = dict(re.findall(r'^\t"(\w+)": \["(.*?)"', MAP, re.M))
MAT = (ROOT / "scripts/Material.gd").read_text(encoding="utf-8")
TEMPO = float(re.search(r"const ARBEIT_TEMPO := ([\d.]+)", MAP).group(1))   # wie _bau_tage im Spiel, hoechstens ein Jahr
RAEUME = set(re.findall(r'^\t"(\w+)": \{\r?$', (ROOT / "scripts/Interior.gd").read_text(encoding="utf-8"), re.M))
SORTE = {k: (n, g) for k, n, g in re.findall(r'"(\w+)": \{"name": "(.*?)".*?"gruen": "(\w+)"\}', MAT)}
FABRIK = {k: re.findall(r'"(\w+)"', v) for k, v in re.findall(r'"(\w+)": \[(.*?)\]', block(MAT, "FABRIKEN"))}
FREUDE = {k: int(v) for k, v in re.findall(r'"(\w+)": (\d+)', block(KAT, "FREUDE"))}
NUTZEN, ART, ARTEN, DEKADEN = texte(KAT, "NUTZEN"), texte(KAT, "ART"), texte(KAT, "ARTEN"), texte(KAT, "DEKADEN")


def daten(i):
    name, preis, co2 = BAU[i]
    g = int(GROESSE.get(i, 2))
    leute = int(WOHNEN.get(i, 0))
    arbeit = 3 if leute else int(ARBEIT.get(i, max(5, math.floor(preis / 600 + 0.5))))
    return {
        "id": i, "Name": name, "Art": ARTEN[ART.get(i, "umwelt")].split(" ", 1)[1], "ab Jahr": int(JAHR[i]),
        "Größe": f"{g}x{g}", "Preis €": int(preis), "Bautage": math.ceil(min(365, min(365, max(0.4, preis / 250)) / TEMPO)),
        "CO2 t": -int(co2), "Einnahmen €/Monat": int(GELD.get(i, 0) / 12), "Zufriedenheit": FREUDE.get(i, 0), "Einwohner": leute,
        "Arbeitsplätze": "Forscher nach Wahl" if i == "forschungshalle" else arbeit, "Max": "kann hinein" if i in FABRIK or i in RAEUME else "läuft allein",
        "braucht Material": " und ".join(SORTE[x][0] for x in FABRIK.get(i, [])),
        "liefert Material": " und ".join(n for n, g in SORTE.values() if g == i),
        "braucht Erfindung": PRODUKT.get(BRAUCHT.get(i, ""), ""),
        "Bild": "ja" if (ROOT / f"assets/gebaeude/{i}_1.png").exists() else "fehlt",
        "Nutzen": NUTZEN.get(i, "Gehört zu Max' Betrieb, baut und lagert Umwelttechnik."),
    }


alle = [daten(i) for i in sorted(BAU, key=lambda i: JAHR[i])]
with open(ROOT / "docs/bauwerke.csv", "w", encoding="utf-8-sig", newline="") as f:
    w = csv.DictWriter(f, alle[0].keys(), delimiter=";")
    w.writeheader()
    w.writerows(alle)

md = ["# Bauwerke: Metadaten", "",
      f"{len(alle)} Bauwerke, {sum(a['Bild'] == 'fehlt' for a in alle)} noch ohne Bild. Erzeugt mit `python tools/bauwerke_liste.py`, nicht von Hand ändern.",
      "Preis und Bauzeit gelten ohne Rabatte. Die gleichen Daten für Excel: `docs/bauwerke.csv`. Bild-Prompts: `docs/gebaeude_prompts.md`."]
for dek, titel in DEKADEN.items():
    gruppe = [a for a in alle if a["ab Jahr"] // 10 * 10 == int(dek)]
    sp = list(gruppe[0].keys())
    md += ["", f"## {dek}er: {titel} ({len(gruppe)})", "", "| " + " | ".join(sp) + " |", "|" + "---|" * len(sp)]
    md += ["| " + " | ".join(str(v) for v in a.values()) + " |" for a in gruppe]
(ROOT / "docs/bauwerke.md").write_text("\n".join(md) + "\n", encoding="utf-8", newline="\n")
print(len(alle), "Bauwerke,", sum(a["Bild"] == "fehlt" for a in alle), "ohne Bild")
