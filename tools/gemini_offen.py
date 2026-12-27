"""Baut docs/gemini_offen.html und docs/gemini_offen.md: alle Bilder, die noch fehlen, mit Prompt zum Kopieren.

Offen ist ein Bogen aus docs/bilderbogen.md, solange assets/bogen_roh/bogen_<nr>.* fehlt.
Dazu kommt der Roboter K.I. aus docs/ki_roboter.md, solange assets/ki_roboter_freut.png fehlt,
die Artikel aus tools/artikelbogen.py und die umgebauten alten Werke (<id>_4).

Aufruf (im Projektordner):  python tools/gemini_offen.py
"""
import base64
import html
import io
import re
from pathlib import Path

from PIL import Image

import verkehrsbogen
from artikelbogen import BOGEN, prompt as prompt_artikel

ROOT = Path(__file__).resolve().parent.parent
offen = []
if not (ROOT / "assets/ki_roboter_freut.png").exists():
    t = (ROOT / "docs/ki_roboter.md").read_text(encoding="utf-8")
    offen.append(("K.I., der Roboter (4 Gesichter)", "assets/ki_roboter.png", re.search(r"```\n(.*?)```", t, re.S).group(1)))
t = (ROOT / "docs/bilderbogen.md").read_text(encoding="utf-8")
vorlagen = sorted((ROOT / "assets/bogen_roh").glob("bogen_[0-9]*.*"))
vorlagen = [v for v in vorlagen if v.suffix != ".import"]
for nr, titel, prompt in re.findall(r"^## Bogen (\d+): (.*?)\n.*?```\n(.*?)```", t, re.S | re.M):
    if not any(v.stem == f"bogen_{int(nr):02d}" or v.stem == f"bogen_{int(nr)}" for v in vorlagen):
        offen.append((f"Bogen {nr}: {titel}", f"assets/bogen_roh/{vorlagen[-1].name}", prompt))

# Artikel fuer Shop und Labor
items = ROOT / "assets/items"
for nr, (titel, sp, re_, art) in BOGEN.items():
    if not all((items / f"{i[0]}.png").exists() for i in art):
        offen.append((f"Bogen {nr}: {titel}", "assets/items/werkbank.png", prompt_artikel(sp, re_, art)))

# Menschen und Fahrzeuge auf der Karte
for nr, (titel, art, fig) in verkehrsbogen.BOGEN.items():
    if not any(v.suffix != ".import" for v in (ROOT / "assets/bogen_roh").glob(f"bogen_{nr}.*")):
        offen.append((f"Bogen {nr}: {titel}", verkehrsbogen.VORLAGE, verkehrsbogen.prompt(art, fig)))

# Staedtische Haeuser (docs/stadthaus_bogen.md), stehen ganz oben
def fehlt(nr):
    return not any(v.suffix != ".import" for v in (ROOT / "assets/bogen_roh").glob(f"bogen_{nr}.*"))


sh = (ROOT / "docs/stadthaus_bogen.md").read_text(encoding="utf-8")
haeuser = [(f"Bogen {nr}: {titel}", "assets/gebaeude/wuerstelbude_1.png", text)
           for nr, titel, text in re.findall(r"^## Bogen (\d+): (.*?)\n.*?```\n(.*?)```", sh, re.S | re.M) if fehlt(nr)]
offen = sorted(haeuser, key=lambda o: "Alte Schule" not in o[0]) + offen

# Laster genau von vorn und hinten, Dinge fuer Spiele und Fluss
for nr, titel, datei, vorlage in (("V16", "Laster von vorn und hinten", "verkehr_ansichten", "docs/vorlage_V16.png"),
                                  ("S6", "Dinge für Spiele und Fluss (Schilf, Kies, Bank von hinten ...)", "spiele_bogen", "")):
    if fehlt(nr):
        text = (ROOT / f"docs/{datei}.md").read_text(encoding="utf-8")
        offen.append((f"Bogen {nr}: {titel}", vorlage, re.search(rf"^## Bogen {nr}\b.*?```\n(.*?)```", text, re.S | re.M).group(1)))

# Holzfaeller am Saegewerk
if not any(v.suffix != ".import" for v in (ROOT / "assets/bogen_roh").glob("bogen_H1.*")):
    h = (ROOT / "docs/holzfaeller_bogen.md").read_text(encoding="utf-8")
    offen.append(("Bogen H1: Holzfäller", verkehrsbogen.VORLAGE, re.search(r"```\n(.*?)```", h, re.S).group(1)))

# Fische und Angler am Fluss
fi = (ROOT / "docs/fische_bogen.md").read_text(encoding="utf-8")
for nr, titel, text in zip(("F1", "F2"), ("Fische", "Angler"), re.findall(r"```\n(.*?)```", fi, re.S)):
    if not any(v.suffix != ".import" for v in (ROOT / "assets/bogen_roh").glob(f"bogen_{nr}.*")):
        offen.append((f"Bogen {nr}: {titel}", verkehrsbogen.VORLAGE, text))

# Vergnuegungspark: Riesenrad und Achterbahn bewegen sich
ki = (ROOT / "docs/kirmes_bogen.md").read_text(encoding="utf-8")
for nr, titel, text in zip(("K1", "K2"), ("Vergnügungspark ohne Gondeln und Zug", "Gondeln und Achterbahn-Wagen"), re.findall(r"```\n(.*?)```", ki, re.S)):
    if not any(v.suffix != ".import" for v in (ROOT / "assets/bogen_roh").glob(f"bogen_{nr}.*")):
        offen.append((f"Bogen {nr}: {titel}", "assets/gebaeude/vergnuegungspark_1.png", text))

# Alte Werke, komplett sauber umgebaut (<id>_4.png)
t = (ROOT / "docs/gebaeude_prompts.md").read_text(encoding="utf-8")
basis = re.search(r"Prompt für die saubere Version.*?```\n(.*?)```", t, re.S).group(1)
tabelle = t[t.index("| id | UMBAU |"):].split("\n\n")[0]
namen = {"kohlekraftwerk": "Kohlekraftwerk", "alte_fabrik": "Alte Fabrik", "gewerbehalle": "Gewerbehalle"}
for gid, umbau in re.findall(r"^\| (\w+) \| (.+?) \|$", tabelle, re.M):
    if gid in namen and not (ROOT / f"assets/gebaeude/{gid}_4.png").exists():
        offen.append((f"{namen[gid]}, sauber umgebaut", f"assets/gebaeude/{gid}_1.png", basis.replace("[UMBAU]", umbau)))

# Raum fuer das Forschungszentrum
if not (ROOT / "assets/zimmer_forschungszentrum.png").exists():
    raum = re.search(r"^## FZ\).*?```\n(.*?)```", t, re.S | re.M).group(1)
    offen.append(("Forschungszentrum von innen", "assets/zimmer_forschungshalle.png", raum))

# Import-Export-Firma: Gebaeude, Person und Raum auf einem Bild
if not (ROOT / "assets/zimmer_handelsfirma.png").exists():
    offen.append(("Import-Export-Firma (Gebäude, Einkäufer Marco und Büro auf einem Bild)", "assets/dreier_roh/montagewerk.jpeg",
                  re.search(r"^## HF\).*?```\n(.*?)```", t, re.S | re.M).group(1)))

def vorlage_bild(pfad):   # klein und mit weissem Grund in der Seite, damit man es auch am Handy speichern kann
    b = Image.open(ROOT / pfad).convert("RGBA")
    b.thumbnail((900, 900))
    weiss = Image.new("RGB", b.size, "white")
    weiss.paste(b, (0, 0), b)
    puffer = io.BytesIO()
    weiss.save(puffer, "JPEG", quality=85)
    return "data:image/jpeg;base64," + base64.b64encode(puffer.getvalue()).decode()


def anleitung(pfad):
    if not pfad:
        return "<p>1. Prompt kopieren und in Gemini einfügen, ohne Vorlage.<br>2. Das fertige Bild an Claude schicken.</p>"
    return f"""<p>1. Dieses Bild speichern (lang drücken) und in Gemini als Vorlage hochladen:</p><img src="{vorlage_bild(pfad)}" alt="Vorlage">
<p>2. Prompt kopieren und einfügen.<br>3. Das fertige Bild an Claude schicken.</p>"""


karten = "".join(f"""<section><h2>{html.escape(a)}</h2>
{anleitung(b)}
<button>Prompt kopieren</button><pre>{html.escape(c.strip())}</pre></section>""" for a, b, c in offen)
(ROOT / "docs/gemini_offen.html").write_text(f"""<!DOCTYPE html><html lang="de"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Green Tycoon: offene Bilder</title>
<style>body{{font:16px/1.5 system-ui,sans-serif;max-width:860px;margin:0 auto;padding:20px;background:#f6f1e2;color:#2b2116}}section{{background:#fff;border:2px solid #6fb9a0;border-radius:12px;padding:16px;margin:18px 0}}h2{{margin:0;font-size:20px}}img{{height:130px;border:1px solid #ccc;border-radius:8px}}button{{font:inherit;font-weight:600;padding:10px 18px;border:0;border-radius:8px;background:#2f7a5f;color:#fff;cursor:pointer}}pre{{white-space:pre-wrap;font-size:13px;max-height:180px;overflow:auto;background:#f3f3ee;padding:10px;border-radius:8px}}code{{background:#eee6cf;padding:1px 5px;border-radius:4px}}</style>
<h1>Offene Bilder für Gemini: {len(offen)}</h1>{karten}
<script>document.querySelectorAll("button").forEach(b=>b.onclick=async()=>{{const p=b.nextElementSibling;try{{await navigator.clipboard.writeText(p.textContent)}}catch(e){{const r=document.createRange();r.selectNodeContents(p);const s=getSelection();s.removeAllRanges();s.addRange(r);document.execCommand("copy")}}b.textContent="Kopiert ✔";setTimeout(()=>b.textContent="Prompt kopieren",2000)}})</script></html>""", encoding="utf-8")
md = [f"# Offene Bilder für Gemini: {len(offen)}\n\nVorlage in Gemini hochladen, Prompt kopieren und einfügen, das fertige Bild mit der Bogen-Nummer an Claude schicken.\n"]
for a, b, c in offen:
    md.append(f"## {a}\n\nVorlage: {f'`{Path(b).name}` (Ordner `{Path(b).parent.as_posix()}`)' if b else 'keine'}\n\n```\n{c.strip()}\n```\n")
(ROOT / "docs/gemini_offen.md").write_text("\n".join(md), encoding="utf-8", newline="\n")
print(len(offen), "offen:", *[o[0] for o in offen], sep="\n  ")
