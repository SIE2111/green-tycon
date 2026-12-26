# Tiere auf der Karte (Bogen T1 und T2)

Je sauberer die Luft, desto mehr Tiere kommen zurück (scripts/Tiere.gd). Bis die Bilder da sind, zeichnet das Spiel einfache Formen.

Fertige Bilder nach `assets/bogen_roh/bogen_T1.png` und `bogen_T2.png` (oder .jpeg), dann `python tools/tiere_schneiden.py`. Ziel: `assets/tiere/<id>_1.png` und `<id>_2.png`.

## Bogen T1: Tiere auf Wiese und im Wald

| Spalte | Tier | id | ab |
|---|---|---|---|
| 1 | Feldhase | `hase` | bald, wenn die Luft etwas besser ist |
| 2 | Eichhörnchen | `eichhoernchen` | am Wald |
| 3 | Igel | `igel` | Wiese |
| 4 | Reh | `reh` | am Wald |
| 5 | Fuchs | `fuchs` | am Wald, bei guter Luft |

Oben: steht und frisst. Unten: läuft.

```
One wide image, 16:9 landscape, with exactly TEN separate drawings arranged in a grid of 5 columns and 2 rows: five different wild animals of a central European meadow and forest, each one shown twice.
Style: hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, warm natural colours, friendly, for children aged 12 and up. Light from the upper left.
Camera: side view seen slightly from above, about 30 degrees. EVERY animal faces to the RIGHT.
Simple strong colours and clear shapes, so that each animal stays readable at only 25 pixels height. Natural animals, no clothes, no human faces.
Top row: the animal stands still and eats or looks around. Bottom row: the same animal walks or runs to the right, legs in the middle of a step. Same design, same colours and same size as the drawing above it.
Column 1: brown hare with long ears, top: sitting upright, bottom: leaping
Column 2: red squirrel with a bushy tail, top: sitting and holding a hazelnut, bottom: running
Column 3: hedgehog, top: sniffing at the ground, bottom: walking
Column 4: roe deer without antlers, top: head down, grazing, bottom: walking with the head up
Column 5: red fox with a white tail tip, top: sitting, bottom: trotting
Very important: wide empty pure white space between all ten drawings and around them. Nothing touches or overlaps a neighbour.
Plain pure white background, no shadow on the ground, no grass, no grid lines, no frames, no text, no letters, no numbers, no labels, no logo.
```

## Bogen T2: Vögel

| Spalte | Vogel | id | ab |
|---|---|---|---|
| 1 | Spatz | `spatz` | immer ein paar |
| 2 | Schwalbe | `schwalbe` | bei besserer Luft |
| 3 | Mäusebussard | `bussard` | bei guter Luft |
| 4 | Weißstorch | `storch` | erst bei sauberer Luft |

Oben: Flügel oben. Unten: Flügel unten.

```
One wide image, 16:9 landscape, with exactly EIGHT separate drawings arranged in a grid of 4 columns and 2 rows: four different birds, each one shown twice while flying.
Style: hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, warm natural colours, friendly, for children aged 12 and up. Light from the upper left.
Camera: seen from the side and slightly from above, about 30 degrees. EVERY bird flies to the RIGHT.
Simple strong colours and clear shapes, so that each bird stays readable at only 25 pixels width.
Top row: both wings are raised high. Bottom row: the same bird with both wings pushed down. Same design, same colours, same body size and body position as the drawing above it.
Column 1: house sparrow, brown and grey
Column 2: barn swallow, dark blue back, white belly, red throat, long forked tail
Column 3: common buzzard, brown with light patches, broad wings
Column 4: white stork, white body, black wing tips, long red beak and long red legs stretched backwards
Very important: wide empty pure white space between all eight drawings and around them. Nothing touches or overlaps a neighbour.
Plain pure white background, the white stork has a closed dark outline all around and light grey shading, no clouds, no shadow, no grid lines, no frames, no text, no letters, no numbers, no labels, no logo.
```
