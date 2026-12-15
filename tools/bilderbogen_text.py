# Prompts der Sammelbilder neu schreiben (docs/bilderbogen.md) aus tools/bilderbogen.json, docs/bauwerke.csv und docs/gebaeude_prompts.md.
# Aufruf im Projektordner:  python tools/bilderbogen_text.py
import csv,json
t=open("docs/gebaeude_prompts.md",encoding="utf-8").read(); d={}
for l in t.splitlines():
    c=[x.strip() for x in l.strip("|").split("|")]
    if l.startswith("| ") and len(c)>=3: d.setdefault(c[0],c[-1])
nach={r["id"]:r for r in csv.DictReader(open("docs/bauwerke.csv",encoding="utf-8-sig"),delimiter=";")}
alt=json.load(open("tools/bilderbogen.json",encoding="utf-8")); B=[("",[nach[i] for i in b["ids"]]) for b in alt.values()]; R=sum([b[1] for b in B],[])
J={}; md=["# Sammelbilder für Gemini","",
f"{len(B)} Bilder statt {len(R)} einzelner: Auf jedem Bild sind mehrere Gebäude, das Spiel-Werkzeug schneidet sie auseinander.","",
"## So geht es","1. Prompt kopieren und das Bild **Biomasse-Heizwerk** (`assets/gebaeude_roh/biomasse_1.webp`) als Stil-Vorlage mit hochladen. Wenn möglich die höchste Auflösung wählen.",
"2. Kurz prüfen: Anzahl richtig, Reihenfolge richtig, überall weißer Abstand, keine Schrift. Sonst neu erzeugen lassen.",
"3. Bild speichern und Claude die Nummer sagen, zum Beispiel „Bogen 1 fertig“.","",
"Ablage für das Werkzeug: `assets/bogen_roh/bogen_01.png` (auch jpg oder webp), dann `python tools/bogen_schneiden.py` und `python tools/gebaeude_freistellen.py`.",""]
POS={6:["top left","top center","top right","bottom left","bottom center","bottom right"],4:["top left","top right","bottom left","bottom right"]}
W={1:"ONE",2:"TWO",3:"THREE",4:"FOUR",5:"FIVE",6:"SIX"}
for i,(g,k) in enumerate(B,1):
    sp=3 if len(k) in (3,5,6) else 2
    if len(k)<=sp: rows,cols=1,len(k)
    else: rows,cols=2,sp
    pos=POS[6] if sp==3 else POS[4]
    if rows==1: pos={1:["center"],2:["left","right"],3:["left","center","right"]}[cols]
    J["%02d"%i]={"spalten":cols,"reihen":rows,"ids":[r["id"] for r in k]}
    fmt="1:1 square" if cols==rows else ("3:2 landscape" if (cols,rows)==(3,2) else "wide landscape")
    n=W[len(k)]
    md+=[f"## Bogen {i:02d}: "+", ".join(r["Name"] for r in k),f"Ab {k[0]['ab Jahr']}. Reihenfolge: von links nach rechts, oben zuerst.","","```",
f"One image, {fmt}, with exactly {n} separate isometric game buildings arranged in a grid of {cols} columns and {rows} row{'s' if rows>1 else ''}.",
"Use the uploaded picture only as a reference for drawing style, camera angle and plot shape.",
"Style: hand-drawn ink outlines with soft watercolor and gouache shading, detailed but readable, classic city building game.",
"Camera for every building: true isometric 2:1 view from the south, 30 degrees from above, light from the upper left.",
"The buildings are big and generous: each one fills most of its plot, only a narrow green strip stays free along the edges. Parks, forests and fields fill the whole plot.",
f"Each building stands on its own square plot, shown as a diamond with grass and paths, a low wooden fence along the two front edges and a low dense green hedge (no fence) along the two back edges. All diamonds are drawn at exactly the same size in the picture; on plots with more tiles everything is drawn smaller and with more detail.",
"Very important: wide empty pure white space between all buildings and around them. Nothing touches or overlaps, no shadow reaches a neighbour.",
"Plain pure white background, no grid lines, no frames, no text, no numbers, no labels, no logo, no people.","The buildings:"]
    md+=[f"{a}. {p} (plot of {r['Größe']} tiles): {d[r['id']]}" for a,(p,r) in enumerate(zip(pos,k),1)]+["```",""]
open("docs/bilderbogen.md","w",encoding="utf-8",newline="\n").write("\n".join(md))
open("tools/bilderbogen.json","w",encoding="utf-8",newline="\n").write("{\n"+",\n".join(f' "{a}": {json.dumps(b)}' for a,b in J.items())+"\n}\n")
print(len(B),sum(len(b["ids"]) for b in J.values())); print([ (a,b["ids"]) for a,b in J.items()][:5])
