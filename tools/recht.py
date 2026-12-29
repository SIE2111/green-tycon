"""Datenschutz und Nutzungsbedingungen: aus docs/recht/*.txt werden scripts/RechtTexte.gd (im Spiel)
und web/recht/*.html (Web-Seiten, die Adresse braucht auch der App Store).
Solange in docs/recht/angaben.txt etwas fehlt, bleibt FERTIG = false und das Spiel zeigt nichts davon.
Aufruf: python tools/recht.py"""
import html, json, pathlib
W = pathlib.Path(__file__).resolve().parent.parent
Q = W / "docs/recht"
an = dict(z.split("=", 1) for z in (Q / "angaben.txt").read_text(encoding="utf-8").splitlines() if "=" in z and not z.startswith("#"))
fertig = all(v.strip() for v in an.values())
ziel = W / "web/recht"
ziel.mkdir(parents=True, exist_ok=True)
for alt in ziel.glob("*.html"):
    alt.unlink()
aus = ["extends RefCounted", "# Erzeugt mit tools/recht.py aus docs/recht/*.txt, nicht von Hand aendern", "",
       "const FERTIG := %s" % str(fertig).lower(), "const T := {"]
STIL = "body{font:17px/1.55 system-ui,sans-serif;max-width:44rem;margin:0 auto;padding:1.5rem 1rem 4rem;background:#faf6e8;color:#26301f}h1,h2{color:#1b6434;line-height:1.25}h2{font-size:1.2rem;margin-top:1.8rem}p{margin:.5rem 0}a{color:#1b6434}"
for art in ["datenschutz", "agb"]:
    for sp in ["de", "en"]:
        t = (Q / f"{art}_{sp}.txt").read_text(encoding="utf-8").strip()
        for k in ["NAME", "ANSCHRIFT", "MAIL"]:
            t = t.replace("{%s}" % k, an[k].strip() or "[%s fehlt]" % k)
        t = t.replace("{STAND}", an["STAND_EN" if sp == "en" else "STAND"])
        assert "{" not in t, (art, sp)
        aus.append("\t%s: %s," % (json.dumps(f"{art}_{sp}"), json.dumps(t, ensure_ascii=False)))
        if fertig:
            z = [("<h2>%s</h2>" % html.escape(a[3:])) if a.startswith("## ") else ("<h1>%s</h1>" % html.escape(a[2:])) if a.startswith("# ") else "<p>%s</p>" % html.escape(a) for a in t.split("\n")]
            name = art + ("_en" if sp == "en" else "") + ".html"
            andere = ('<p><a href="%s.html">Deutsch</a></p>' % art) if sp == "en" else ('<p><a href="%s_en.html">English</a></p>' % art)
            (ziel / name).write_text('<!doctype html><html lang="%s"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>%s</title><style>%s</style><body>%s%s</body></html>\n' % (sp, html.escape(t.split("\n")[0][2:]), STIL, andere, "\n".join(z)), encoding="utf-8")
aus += ["}", ""]
(W / "scripts/RechtTexte.gd").write_text("\n".join(aus), encoding="utf-8", newline="\n")
print("fertig" if fertig else "Angaben fehlen: " + ", ".join(k for k, v in an.items() if not v.strip()))
