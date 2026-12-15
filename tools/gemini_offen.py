"""Baut docs/gemini_offen.html: alle Bilder, die noch fehlen, mit Prompt zum Kopieren.

Offen ist ein Bogen aus docs/bilderbogen.md, solange assets/bogen_roh/bogen_<nr>.* fehlt.
Dazu kommt der Roboter K.I. aus docs/ki_roboter.md, solange assets/ki_roboter_freut.png fehlt.

Aufruf (im Projektordner):  python tools/gemini_offen.py
"""
import html
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
offen = []
if not (ROOT / "assets/ki_roboter_freut.png").exists():
    t = (ROOT / "docs/ki_roboter.md").read_text(encoding="utf-8")
    offen.append(("K.I., der Roboter (4 Gesichter)", "assets/ki_roboter.png", re.search(r"```\n(.*?)```", t, re.S).group(1)))
t = (ROOT / "docs/bilderbogen.md").read_text(encoding="utf-8")
vorlagen = sorted((ROOT / "assets/bogen_roh").glob("bogen_*.*"))
vorlagen = [v for v in vorlagen if v.suffix != ".import"]
for nr, titel, prompt in re.findall(r"^## Bogen (\d+): (.*?)\n.*?```\n(.*?)```", t, re.S | re.M):
    if not any(v.stem == f"bogen_{int(nr):02d}" or v.stem == f"bogen_{int(nr)}" for v in vorlagen):
        offen.append((f"Bogen {nr}: {titel}", f"assets/bogen_roh/{vorlagen[-1].name}", prompt))

karten = "".join(f"""<section><h2>{html.escape(a)}</h2>
<p>1. In Gemini dieses Bild als Vorlage hochladen: <code>{html.escape(b)}</code><br>2. Prompt kopieren und einfügen.<br>3. Das fertige Bild herunterladen (volle Größe) und in den Downloads lassen.</p>
<button>Prompt kopieren</button><pre>{html.escape(c.strip())}</pre></section>""" for a, b, c in offen)
(ROOT / "docs/gemini_offen.html").write_text(f"""<!DOCTYPE html><html lang="de"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Green Tycoon: offene Bilder</title>
<style>body{{font:16px/1.5 system-ui,sans-serif;max-width:860px;margin:0 auto;padding:20px;background:#f6f1e2;color:#2b2116}}section{{background:#fff;border:2px solid #6fb9a0;border-radius:12px;padding:16px;margin:18px 0}}h2{{margin:0;font-size:20px}}button{{font:inherit;font-weight:600;padding:10px 18px;border:0;border-radius:8px;background:#2f7a5f;color:#fff;cursor:pointer}}pre{{white-space:pre-wrap;font-size:13px;max-height:180px;overflow:auto;background:#f3f3ee;padding:10px;border-radius:8px}}code{{background:#eee6cf;padding:1px 5px;border-radius:4px}}</style>
<h1>Offene Bilder für Gemini: {len(offen)}</h1>{karten}
<script>document.querySelectorAll("button").forEach(b=>b.onclick=async()=>{{const p=b.nextElementSibling;try{{await navigator.clipboard.writeText(p.textContent)}}catch(e){{const r=document.createRange();r.selectNodeContents(p);const s=getSelection();s.removeAllRanges();s.addRange(r);document.execCommand("copy")}}b.textContent="Kopiert ✔";setTimeout(()=>b.textContent="Prompt kopieren",2000)}})</script></html>""", encoding="utf-8")
print(len(offen), "offen:", *[o[0] for o in offen], sep="\n  ")
