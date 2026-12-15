"""Seite zum Abarbeiten der fehlenden Gebaeudebilder: docs/bauplan.html

Zeigt je Bogen den fertigen Prompt (mit Kopier-Knopf) und die Metadaten der Gebaeude.
Quellen: docs/bilderbogen.md, docs/bauwerke.csv, tools/bilderbogen.json, docs/gebaeude_prompts.md (Werkhalle).
Aufruf:  python tools/bauplan_seite.py   (vorher tools/bauwerke_liste.py)
"""
import csv
import html
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
e = html.escape
daten = {r["id"]: r for r in csv.DictReader(open(ROOT / "docs/bauwerke.csv", encoding="utf-8-sig"), delimiter=";")}
plan = json.loads((ROOT / "tools/bilderbogen.json").read_text(encoding="utf-8"))
md = (ROOT / "docs/bilderbogen.md").read_text(encoding="utf-8")
prompts = dict(re.findall(r"^## Bogen (\d\d):.*?```\n(.*?)\n```", md, re.M | re.S))
halle = re.search(r"## W\) Werkhalle.*?```\n(.*?)\n```", (ROOT / "docs/gebaeude_prompts.md").read_text(encoding="utf-8").replace("\r\n", "\n"), re.S).group(1)


def karte(titel, info, prompt, zeilen=""):
    return f"""<section><h2>{e(titel)}</h2><p>{e(info)}</p>{zeilen}
<button type="button">Prompt kopieren</button><details><summary>Prompt ansehen</summary><pre>{e(prompt)}</pre></details></section>"""


def zahl(x):
    return f"{int(x):,}".replace(",", ".")


teile = []
offen = 0
for nr, b in plan.items():
    g = [daten[i] for i in b["ids"]]
    if all(r["Bild"] == "ja" for r in g):
        continue
    offen += 1
    t = "<div class='tab'><table><tr><th>Nr.</th><th>Gebäude</th><th>ab</th><th>Größe</th><th>Preis</th><th>CO2</th><th>pro Jahr</th><th>Freude</th><th>Leute</th><th>Max</th><th>Material</th></tr>"
    for n, r in enumerate(g, 1):
        leute = f"+{r['Einwohner']} Einwohner" if r["Einwohner"] != "0" else f"{r['Arbeitsplätze']} Arbeitsplätze"
        stoff = "; ".join(x for x in ("braucht " + r["braucht Material"] if r["braucht Material"] else "", "liefert " + r["liefert Material"] if r["liefert Material"] else "") if x) or "keins"
        t += "<tr>" + "".join(f"<td>{e(x)}</td>" for x in (str(n), r["Name"], r["ab Jahr"], r["Größe"], zahl(r["Preis €"]) + " €", r["CO2 t"] + " t", zahl(r["Einnahmen €/Monat"]) + " € im Monat", "+" + r["Zufriedenheit"] if r["Zufriedenheit"] != "0" else "", leute, r["Max"], stoff)) + "</tr>"
    freizeit = "Freizeit: " if all(r["Art"] == "Freizeit" for r in g) else ""
    teile.append(karte(f"Bogen {int(nr)}", f"{freizeit}{len(g)} Gebäude, auf dem Bild von links nach rechts, oben zuerst.", prompts[nr], t + "</table></div>"))
teile.append(karte("Werkhalle mit Meisterin", "Ein Innenraum für alle Fabriken. Hierfür kein Vorlagenbild hochladen.", halle))

seite = """<!DOCTYPE html><html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Green Tycoon: Bauplan</title><style>
body{font:16px/1.5 system-ui,sans-serif;margin:0 auto;padding:20px 16px;max-width:1000px;background:#f4f1e4;color:#22301f}
h1{margin:0 0 8px;font-size:28px}h2{margin:0;font-size:20px}p{margin:6px 0 12px}
section{background:#fffdf5;border:1px solid #d5cfb4;border-radius:8px;padding:16px;margin:16px 0}
.tab{overflow-x:auto;margin-bottom:12px}table{border-collapse:collapse;width:100%;font-size:14px}
th,td{text-align:left;padding:6px 10px 6px 0;border-bottom:1px solid #e5dfc8;vertical-align:top}th{color:#5c6b50;font-weight:600}
button{font:inherit;font-weight:600;background:#2f7a3a;color:#fff;border:0;border-radius:6px;padding:10px 16px;cursor:pointer}
button:focus-visible,summary:focus-visible{outline:3px solid #e0a52e;outline-offset:2px}
details{margin-top:10px}summary{cursor:pointer}pre{white-space:pre-wrap;background:#f0ecd9;padding:12px;border-radius:6px;font-size:13px}
</style></head><body><h1>Bauplan: fehlende Gebäudebilder</h1>
<p>Noch @ANZAHL@ Sammelbilder und ein Innenraum. Je Bogen: Prompt kopieren, Biomasse-Heizwerk als Stil-Vorlage mit hochladen, Bild herunterladen. Danach Claude „fertig“ schreiben.</p>
@TEILE@<script>
document.querySelectorAll('section button').forEach(function(b){b.onclick=function(){
var d=b.parentNode.querySelector('details'),p=d.querySelector('pre'),t=p.textContent;
function ok(){b.textContent='Kopiert';setTimeout(function(){b.textContent='Prompt kopieren'},2000)}
function alt(){d.open=true;var r=document.createRange();r.selectNodeContents(p);var s=getSelection();s.removeAllRanges();s.addRange(r);
try{if(document.execCommand('copy')){ok();return}}catch(x){}b.textContent='Markiert, jetzt Strg+C'}
if(navigator.clipboard)navigator.clipboard.writeText(t).then(ok,alt);else alt()}});
</script></body></html>""".replace("@ANZAHL@", str(offen)).replace("@TEILE@", "\n".join(teile))
(ROOT / "docs/bauplan.html").write_text(seite, encoding="utf-8", newline="\n")
print(offen, "offene Boegen")
