# Fragen vor jeder Erfindung: docs/erfindungsfragen/<Jahrzehnt>.txt -> scripts/ErfindungsFragen.gd
# Aufbau: "== kennung", 4 deutsche Zeilen, "--", dieselben 4 auf Englisch.
# Zeile: Frage|richtig|falsch|falsch|falsch|Erklaerung        Aufruf: python tools/erfindungsfragen.py
import json, pathlib, re, sys
w = pathlib.Path(__file__).resolve().parent.parent
sys.stdout.reconfigure(encoding="utf-8")
de, en, fehler, jz = {}, {}, [], {}
for f in sorted((w / "docs/erfindungsfragen").glob("*.txt")):
    for block in re.split(r"^== ", f.read_text(encoding="utf-8"), flags=re.M)[1:]:
        kopf, _, rest = block.partition("\n")
        pid = kopf.strip()
        teile = rest.strip().split("\n--\n")
        if len(teile) != 2 or pid in de:
            fehler.append(pid + ": Aufbau falsch oder doppelt"); continue
        jz[pid] = f.stem
        for ziel, t in ((de, teile[0]), (en, teile[1])):
            z = [[x.strip() for x in l.split("|")] for l in t.strip().split("\n")]
            if len(z) != 4 or any(len(q) != 6 or "" in q or len(set(q[1:5])) != 4 for q in z):
                fehler.append(pid + ": 4 Fragen mit je 6 Teilen noetig")
            ziel[pid] = z
s = (w / "scripts/BuildingMap.gd").read_text(encoding="utf-8")
jahre = {k: int(v) for k, v in re.findall(r'"(\w+)": (\d+)', re.search(r"var PRODUCT_YEAR := \{(.*?)\}", s).group(1))}
fehler += ["fehlt: " + p for p in jahre if p != "stahl" and p not in de]
fehler += ["unbekannt: " + p for p in de if p not in jahre]
fehler += ["falsches Jahrzehnt: " + p for p in de if p in jahre and jahre[p] // 10 * 10 != int(jz[p])]
if fehler:
    print("\n".join(fehler)); sys.exit(1)
def gd(d):
    return "{\n" + "".join('\t"%s": %s,\n' % (p, json.dumps(q, ensure_ascii=False)) for p, q in d.items()) + "}\n"
(w / "scripts/ErfindungsFragen.gd").write_text(
    "extends RefCounted\n# Erzeugt von tools/erfindungsfragen.py, nicht von Hand aendern.\n# [Frage, richtig, falsch, falsch, falsch, Erklaerung]\n\nconst DE := "
    + gd(de) + "\nconst EN := " + gd(en), encoding="utf-8", newline="\n")
print(len(de), "Erfindungen,", sum(map(len, de.values())), "Fragen je Sprache")
