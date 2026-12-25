# Fische und Angler am Fluss: zwei Bilder

Nach dem Projekt „Der Fluss lebt wieder“ springen Fische aus dem Wasser. Bisher malt sie das Programm aus einfachen Formen.

## So geht es
1. Bei Gemini `assets/gebaeude/wuerstelbude_1.png` als Stil-Vorlage hochladen und den Prompt ganz kopieren.
2. Prüfen: 8 Zeichnungen, 4 nebeneinander, 2 Reihen, Hintergrund überall kräftig pink, keine Schrift.
3. Speichern als `assets/bogen_roh/bogen_F1.png` (Fische) und `assets/bogen_roh/bogen_F2.png` (Angler), oder das Bild an Claude schicken.
4. `python tools/weide_schneiden.py` macht daraus `assets/fluss/<id>.png`. Springende Fische zeigt das Spiel dann von selbst.

## Metadaten Bogen F1: Fische

| Feld | Zeile, Spalte | id | Fisch | Erkennungszeichen |
|---|---|---|---|---|
| 1 | oben 1 | `forelle` | Bachforelle | rote Punkte mit hellem Rand |
| 2 | oben 2 | `aesche` | Äsche | große, bunte Rückenflosse |
| 3 | oben 3 | `barbe` | Barbe | vier Bartfäden am Maul |
| 4 | oben 4 | `lachs` | Lachs | groß, silbern, schwarze Tupfen |
| 5 | unten 1 | `hecht` | Hecht | lang, Maul wie ein Entenschnabel |
| 6 | unten 2 | `barsch` | Flussbarsch | dunkle Streifen, rote Flossen |
| 7 | unten 3 | `rotauge` | Rotauge | silbern, rotes Auge |
| 8 | unten 4 | `aal` | Aal | lang wie eine Schlange |

```
One image, 16:9 landscape, with exactly EIGHT separate fish for a children's city building game, arranged in a grid of 4 columns and 2 rows.
Use the uploaded picture only as a reference for drawing style and colours. Do not draw the building.
Style: hand-drawn ink outlines with soft watercolor shading, bright, friendly, clear shapes that are still easy to recognise when only 50 pixels long. Correct natural look of each species, not a cartoon face.
Every fish is seen exactly from the side, complete from mouth to tail fin, head pointing to the RIGHT, the body slightly bent like a leaping fish, all fins spread. All fish are drawn about equally long.
Every fish stands alone in the middle of its cell. Wide empty space between all fish, nothing touches or overlaps. No water, no splash, no bubbles, no shadow.
Background: one flat, pure magenta colour (#FF00FF) everywhere, no gradient. No magenta or neon pink inside the fish.
No text, no numbers, no labels, no grid lines, no frames, no logo, no people, no fishing rod.
The fish:
1. row 1: brown trout, golden brown with black spots and red spots with pale rings
2. row 1: European grayling, silver grey, very large high colourful dorsal fin
3. row 1: common barbel, slim, olive brown and golden, four barbels at the mouth, reddish fins
4. row 1: Atlantic salmon, strong silver body, few small black spots, blue grey back
5. row 2: northern pike, long green body with pale yellow spots, flat long snout like a duck bill
6. row 2: European perch, green yellow with dark vertical stripes, spiny dorsal fin, orange red lower fins
7. row 2: common roach, silver body, red eye, reddish fins
8. row 2: European eel, long thin snake-like dark olive body with pale belly, gently curved
```

## Metadaten Bogen F2: Angler

| Feld | Zeile, Spalte | id | im Spiel |
|---|---|---|---|
| 1 | oben 1 | `angler_steht` | steht am Ufer, Schnur im Wasser |
| 2 | oben 2 | `angler_wurf` | holt zum Wurf aus |
| 3 | oben 3 | `angler_drill` | Rute biegt sich, ein Fisch zieht |
| 4 | oben 4 | `angler_freut` | hält lachend einen Fisch hoch |
| 5 | unten 1 | `anglerin_sitzt` | sitzt auf dem Klappstuhl und wartet |
| 6 | unten 2 | `anglerin_kescher` | hält den Kescher nach unten |
| 7 | unten 3 | `anglerin_misst` | misst einen Fisch mit dem Maßband |
| 8 | unten 4 | `anglerin_frei` | lässt den Fisch wieder frei |

```
One image, 16:9 landscape, with exactly EIGHT separate drawings for a children's city building game, arranged in a grid of 4 columns and 2 rows: two friendly anglers in different poses.
Use the uploaded picture only as a reference for the camera angle, the drawing style and the colours. Do not draw the building.
Style: hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, warm natural colours, for children aged 12 and up. Light from the upper left.
Camera: isometric view from above at about 30 degrees, exactly like in the uploaded picture.
Slightly big heads and simple strong colours, so that the figures stay readable at only 45 pixels height. Always the full body from hat to boots. Same body size in all eight drawings.
Top row, always the SAME elderly man: grey moustache, green hat, olive fishing vest, blue shirt, brown rubber boots. He faces the lower right corner of the picture:
Column 1: standing calmly, holding a thin fishing rod forward with both hands, a short piece of line hanging from its tip.
Column 2: swinging the rod back over his shoulder to cast.
Column 3: leaning back, the rod strongly bent, he pulls hard, excited face.
Column 4: laughing, holding up a silver fish with both hands, no rod.
Bottom row, always the SAME young woman: brown ponytail, yellow rain jacket, dark trousers, orange rubber boots. She faces the lower right corner of the picture:
Column 1: sitting on a small folding chair, holding a fishing rod, a small green tackle box beside her.
Column 2: standing bent forward, holding a landing net with a long handle down in front of her, no fish.
Column 3: kneeling, measuring a fish that lies on a wet mat with a measuring tape.
Column 4: kneeling, gently lowering a fish with both hands to let it swim away. No water in the picture.
Every drawing stands alone in the middle of its cell. Wide empty space between all drawings, nothing touches or overlaps, also not the rods. No ground, no grass, no water, no cast shadow.
Background: one flat, pure magenta colour (#FF00FF) everywhere, no gradient. No magenta or neon pink inside the figures.
No text, no numbers, no labels, no grid lines, no frames, no logo.
```
