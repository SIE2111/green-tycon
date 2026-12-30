# Prueft docs/ausschreibung_fragen.txt (deutsch) und _en.txt (englisch, gleiche Reihenfolge) und macht daraus
# scripts/AusschreibungFragen.gd fuers Spiel und docs/ausschreibung_fragen.html zum Ansehen (richtige Antwort gruen)
import html, os, collections
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
SOLL = {"T": 6, "U": 4, "V": 2, "S": 2, "M": 4, "D": 2, "G": 2, "E": 2}
NAME = {"T": "🔧 Technik", "U": "🌿 Umwelt", "V": "🚦 Verkehr", "S": "👥 Soziales", "M": "🔢 Mathe", "D": "📖 Deutsch", "G": "🏺 Geschichte", "E": "🌍 Geografie"}
pro, fehler, alle = [], [], set()
for z in open("docs/ausschreibung_fragen.txt", encoding="utf-8"):
    z = z.strip()
    if not z or z[0] == "#":
        continue
    if z.startswith("=="):
        pro.append(([x.strip() for x in z[2:].split("|")], []))
        continue
    t = z.split("|")
    if len(t) != 7 or t[0] not in SOLL or len(set(t[2:6])) != 4 or not all(t) or t[1] in alle and not t[1].startswith("Welches Wort ist richtig"):
        fehler.append(z)
    alle.add(t[1])
    pro[-1][1].append(t)
for k, f in pro:
    if collections.Counter(t[0] for t in f) != SOLL:
        fehler.append(k[0] + " Mischung " + str(collections.Counter(t[0] for t in f)))
lang = sum(len(t[2]) > max(map(len, t[3:6])) for _, f in pro for t in f)
print(len(pro), "Projekte,", sum(len(f) for _, f in pro), "Fragen, richtige ist die laengste:", lang, "Fehler:", fehler)
e = html.escape
o = ["""<!DOCTYPE html><html lang="de"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Fragen zur Ausschreibung</title>
<style>body{font:16px/1.45 system-ui,sans-serif;max-width:720px;margin:auto;padding:14px;color:#1d2b22;background:#f6faf5}
summary{font-weight:700;font-size:18px;padding:12px 4px;cursor:pointer}details{background:#fff;border:1px solid #cfe0d2;border-radius:10px;margin:8px 0;padding:0 12px}
h3{margin:14px 0 4px;color:#2d6a3e;font-size:15px}.f{margin:0 0 14px}.f b{display:block}.r{color:#14702f;font-weight:600}.e{color:#5b6b60;font-size:14px}ul{margin:2px 0;padding-left:20px}</style>
<h1>Fragen zur Ausschreibung</h1><p>17 Projekte mit je 24 Fragen, alle kommen in zufälliger Reihenfolge, 20 müssen richtig sein. Beim zweiten Versuch sind es dieselben Fragen. Die richtige Antwort ist grün, im Spiel werden die vier Antworten gemischt. Der graue Satz kommt nur, wenn Max falsch lag. Zum Öffnen auf ein Projekt tippen.</p>"""]
for k, f in pro:
    o.append(f"<details><summary>{k[1]}: {e(k[2])}</summary>")
    alt, nr = "", 0
    for t in f:
        if t[0] != alt:
            alt = t[0]; o.append(f"<h3>{NAME[alt]}</h3>")
        nr += 1
        o.append(f'<div class="f"><b>{nr}. {e(t[1])}</b><ul><li class="r">✔ {e(t[2])}</li>' + "".join(f"<li>{e(x)}</li>" for x in t[3:6]) + f'</ul><div class="e">{e(t[6])}</div></div>')
    o.append("</details>")
open("docs/ausschreibung_fragen.html", "w", encoding="utf-8").write("\n".join(o))

# ---- fuers Spiel ----
en, k = {}, None
for z in open("docs/ausschreibung_fragen_en.txt", encoding="utf-8"):
    z = z.strip()
    if z.startswith("=="):
        k = z[2:].strip(); en[k] = []
    elif z and z[0] != "#":
        t = z.split("|")
        assert len(t) == 7 and len(set(t[2:6])) == 4 and all(t), z
        en[k].append(t)
for k, f in pro:
    assert [t[0] for t in f] == [t[0] for t in en[k[0]]], (k[0], [t[1] for t in en[k[0]]])
gd = lambda t: "\t\t[" + ", ".join('"%s"' % x.replace('"', '\\"') for x in t) + "],"
aus = ["# Erzeugt mit tools/ausschreibung_seite.py aus docs/ausschreibung_fragen.txt und _en.txt, nicht von Hand aendern",
       "# je Frage: [Thema, Frage, richtig, falsch, falsch, falsch, Erklaerung]"]
for name, wo in [("DE", {k[0]: f for k, f in pro}), ("EN", en)]:
    aus.append("const %s := {" % name)
    for k, f in wo.items():
        aus += ['\t"%s": [' % k] + [gd(t) for t in f] + ["\t],"]
    aus.append("}")
open("scripts/AusschreibungFragen.gd", "w", encoding="utf-8", newline="\n").write("\n".join(aus) + "\n")
