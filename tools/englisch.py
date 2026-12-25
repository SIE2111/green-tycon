# Englisch-Woerterbuecher (scripts/englisch/<teil>.gd) aus nummerierten Listen.
#   python tools/englisch.py liste <teil> <datei.gd[:von-bis]> ...   -> tools/englisch/<teil>.de
#   dann tools/englisch/<teil>.en schreiben, je Zeile "nr|englisch"
#   python tools/englisch.py bauen <teil>
import io, os, re, sys, glob

def texte(angabe):
    pfad, _, bereich = angabe.partition(":")
    zeilen = io.open(pfad, encoding="utf-8").read().split("\n")
    if bereich:
        von, bis = bereich.split("-")
        zeilen = zeilen[int(von) - 1:int(bis)]
    for z in zeilen:
        t = z.strip()
        if t.startswith(("#", "print", "push_")):
            continue
        for m in re.finditer(r'"((?:[^"\\]|\\.)*)"|(#.*$)', z):
            s = m.group(1)
            if s is None or s.startswith(("res://", "user://", "http")) or "\\\\" in s:
                continue
            if not re.search(r"[A-Za-zÄÖÜäöüß]{2,}", s):
                continue
            # Kennungen (klein, ein Wort) sind keine Anzeigetexte
            if re.fullmatch(r"[a-z0-9_]+", s) or re.fullmatch(r"[a-z_]+/[a-z_/]+", s):
                continue
            yield s

def vorhanden(ausser):
    da = set()
    for f in glob.glob("tools/englisch/*.de"):
        if os.path.basename(f) != ausser + ".de":
            da.update(l.split("|", 1)[1] for l in io.open(f, encoding="utf-8").read().splitlines())
    return da

art, teil = sys.argv[1], sys.argv[2]
os.makedirs("tools/englisch", exist_ok=True)
if art == "liste":
    da, neu = vorhanden(teil), []
    for a in sys.argv[3:]:
        for s in texte(a):
            if s not in da:
                da.add(s)
                neu.append(s)
    io.open("tools/englisch/%s.de" % teil, "w", encoding="utf-8").write("".join("%d|%s\n" % (i, s) for i, s in enumerate(neu)))
    print(len(neu), "Texte")
else:
    de = dict(l.split("|", 1) for l in io.open("tools/englisch/%s.de" % teil, encoding="utf-8").read().splitlines())
    en = dict(l.split("|", 1) for l in io.open("tools/englisch/%s.en" % teil, encoding="utf-8").read().splitlines() if "|" in l)
    platz = lambda s: sorted(re.findall(r"%[+]?[0-9.]*[sdf]", s))
    paare = []
    for nr, s in en.items():
        if "{1}" not in s and platz(s) != platz(de[nr]):
            print("Platzhalter passen nicht:", nr, de[nr], "->", s)
            continue
        paare.append('\t"%s": "%s",' % (de[nr], s))
    io.open("scripts/englisch/%s.gd" % teil, "w", encoding="utf-8").write(
        "# Erzeugt mit tools/englisch.py, nicht von Hand aendern\nconst T := {\n" + "\n".join(paare) + "\n}\n")
    print(len(paare), "Paare,", len(de) - len(en), "ohne Uebersetzung")
