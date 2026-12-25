# Vergnügungspark: Riesenrad und Achterbahn, die sich bewegen

Im jetzigen Bild sind Gondeln und Zug fest aufgemalt und wurden nachträglich wegretuschiert, daher die Flecken.
Darum zwei neue Bilder: der Park **ohne** Gondeln und Zug (K1), dazu Gondeln und Wagen einzeln (K2). Das Spiel bewegt sie.

## So geht es
1. Bei Gemini `assets/gebaeude_roh/vergnuegungspark_1` (oder `assets/gebaeude/vergnuegungspark_1.png`) hochladen und den Prompt ganz kopieren.
2. K1 prüfen: keine einzige Gondel am Rad, kein Zug auf der Schiene, zwischen Speichen und Holzstützen überall Pink, kein Weiß.
3. Speichern als `assets/bogen_roh/bogen_K1.png` und `assets/bogen_roh/bogen_K2.png`, oder die Bilder an Claude schicken.
4. Bogen K2 schneidet `python tools/weide_schneiden.py` nach `assets/kirmes/`. Bei K1 liest Claude Rad und Schiene im Bild neu ab.

## Metadaten Bogen K1: der Park ohne Gondeln und Zug

| Feld | id | im Spiel |
|---|---|---|
| ganzes Bild | `vergnuegungspark` | 6x6 Kacheln, steht still |

```
Edit the uploaded picture of the isometric amusement park. Keep the same camera angle, the same drawing style, the same colours, the same diamond-shaped ground and the same position of every building.
Change only these things:
1. Ferris wheel: remove ALL cabins. The wheel is empty: a clean white steel wheel with two thin parallel rims, 16 straight evenly spaced spokes from the hub to the rim and 16 small round hooks on the rim. The rim is complete and unbroken all the way round. Two strong support legs on each side, a red and gold hub in the middle. No cabin, no people.
2. Roller coaster: remove the train. The track is empty and forms one single closed loop: two brown rails with wooden sleepers, clearly visible all the way round, on wooden supports. No cars, no people.
3. Draw the whole wheel and the whole track completely, nothing may be cut off at the edge of the picture.
Background: one flat, pure magenta colour (#FF00FF) everywhere outside the park, and also in every gap: between the spokes of the wheel, between the wooden supports of the roller coaster and between the fence posts. No white areas, no gradient, no sky, no shadow outside the ground.
No magenta or neon pink inside the park.
Hand-drawn ink outlines, soft watercolour shading, light from the upper left, for children aged 12 and up.
No text, no numbers, no labels, no frames, no logo.
```

## Metadaten Bogen K2: Gondeln und Wagen

| Feld | Zeile, Spalte | id | im Spiel |
|---|---|---|---|
| 1 | oben 1 | `gondel_rot` | hängt am Riesenrad |
| 2 | oben 2 | `gondel_orange` | hängt am Riesenrad |
| 3 | oben 3 | `gondel_gelb` | hängt am Riesenrad |
| 4 | unten 1 | `bahn_vorn` | erster Wagen der Achterbahn |
| 5 | unten 2 | `bahn_mitte` | die Wagen dahinter |
| 6 | unten 3 | (leer) | |

```
One image, 16:9 landscape, with exactly FIVE separate drawings for a children's city building game, arranged in a grid of 3 columns and 2 rows. The last cell, bottom right, stays completely empty.
Use the uploaded picture only as a reference for the drawing style and the colours. Do not draw the park.
Style: hand-drawn ink outlines, soft watercolour shading, warm natural colours, light from the upper left. Simple, strong shapes that are still easy to recognise at only 40 pixels.
Top row: three ferris wheel cabins of exactly the same shape and size, hanging straight down. Each cabin has a short metal hanger with a round ring in the exact middle on top, a curved roof, large open windows with two happy small passengers inside, and a rounded floor. Seen from slightly above, front view, upright and symmetrical.
Column 1: red cabin with cream-coloured roof. Column 2: orange cabin with cream-coloured roof. Column 3: yellow cabin with cream-coloured roof.
Bottom row: two roller coaster cars of the same size, seen exactly from the side, driving to the RIGHT, perfectly level, small wheels at the bottom.
Column 1: the front car, red with a golden stripe and a rounded nose at the right end, two laughing passengers with raised arms.
Column 2: a middle car, red with a golden stripe, straight at both ends, two laughing passengers.
Column 3: empty, only background.
Every drawing stands alone in the middle of its cell. Wide empty space between all drawings, nothing touches or overlaps. No rails, no wheel, no ground, no shadow.
Background: one flat, pure magenta colour (#FF00FF) everywhere, no gradient. No magenta or neon pink inside the drawings.
No text, no numbers, no labels, no grid lines, no frames, no logo.
```
