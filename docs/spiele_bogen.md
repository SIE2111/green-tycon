# Bilder für die Karten-Spiele (zwei Bögen, je 9 Dinge)

Diese Dinge zeichnet der Code noch als einfache Formen (Stand 27.12.2026; Bogen S5 ist fertig und im Spiel, es fehlt nur noch S6). Jedes Bild einzeln erzeugen und nach
`assets/bogen_roh/bogen_S5.png` und `bogen_S6.png` legen (oder an Claude schicken), dann `python tools/weide_schneiden.py`
(Ziel `assets/spiele/<id>.png`). Bilder mit `_hinten` machen beim Drehen aus zwei Ansichten vier.
Der Fuchs kommt aus `assets/tiere/fuchs_1.png`, die Blumen der Bienenweide aus Bogen S3 (docs/blumen_bogen.md).

| Bogen | Nr | id | Spiel |
|---|---|---|---|
| S5 | 1, 2 | stall, stall_hinten | Hühner im Obstgarten |
| S5 | 3, 4 | sandbad, napf | Hühner im Obstgarten |
| S5 | 5, 6 | unterstand, unterstand_hinten | Pferdekoppel |
| S5 | 7, 8 | kroete, eimer | Krötenzaun |
| S5 | 9 | truhe | Schatzsuche |
| S6 | 1 | loch | Schatzsuche |
| S6 | 2, 3 | bank_hinten, gartentisch_hinten | Lieblingsplatz |
| S6 | 4 bis 7 | jakobskreuzkraut, herbstzeitlose, gaensebluemchen, wiesenklee | Pferdekoppel |
| S6 | 8, 9 | schilf, kies | Der Fluss lebt wieder |

## Bogen S5

```
Nine separate game objects in a grid of 3 columns and 3 rows.
Row 1: (1) a small wooden chicken coop on short legs, red tiled gable roof, a little open hatch with a ramp on the front side facing lower left, a wire window; (2) exactly the same chicken coop seen from behind, turned by 180 degrees, closed plank wall with one small air slot, no hatch; (3) a round shallow dust bath for hens, low ring of flat stones filled with fine pale sand, a few feathers.
Row 2: (4) a low round metal drinking bowl full of clear water; (5) an open horse shelter of brown timber, four posts, sloping wooden roof, open front facing lower left, hay rack and straw inside; (6) exactly the same horse shelter seen from behind, closed plank back wall.
Row 3: (7) one brown common toad sitting, warty skin, golden eyes, friendly but true to nature; (8) a blue plastic bucket with a metal handle, empty; (9) an old open wooden treasure chest with brass fittings, a little soil on it, filled with colourful paper seed packets showing painted vegetables.
Every object isolated, centred in its own cell, about the same size, nothing touches or crosses a cell, wide empty space between them. Three-quarter view from above (isometric 2:1), like a building game.
Flat pure magenta (#FF00FF) background everywhere. No ground, no grass patch, no base plate, no shadow on the background. No bright magenta inside the objects.
Hand-drawn ink outlines, soft watercolour shading, light from the upper left, natural slightly muted colours, for children aged 12 and up.
No animals unless listed, no people, no text, no numbers, no labels, no frames, no logo.
```

## Bogen S6

```
Nine separate game objects in a grid of 3 columns and 3 rows.
Row 1: (1) a small freshly dug hole with a heap of dark soil and a spade stuck in the heap; (2) a park bench seen from behind, turned by 180 degrees, green wooden slats and curved black cast-iron sides, we look at the back of the backrest; (3) a round light wooden garden table with a red and white striped parasol, one wicker armchair with a green cushion standing behind the table on the left.
Row 2, single wild plants, botanically correct: (4) common ragwort (Jacobaea vulgaris), tall branched stem, deeply cut leaves, many small yellow daisy-like flowers on top; (5) autumn crocus (Colchicum autumnale), a group of four pale lilac cup flowers on white stalks, without any leaves; (6) a small tuft of common daisies, white petals, yellow centre, flat green leaf rosette.
Row 3: (7) a small tuft of red clover, pale rose round flower heads, three-part leaves; (8) a clump of green reeds with brown cattails, as it grows on a river bank; (9) a small flat bank of rounded grey and beige river pebbles.
Every object isolated, centred in its own cell, about the same size, nothing touches or crosses a cell, wide empty space between them. Three-quarter view from above (isometric 2:1), like a building game.
Flat pure magenta (#FF00FF) background everywhere. No ground, no grass patch, no base plate, no shadow on the background. No bright magenta inside the objects.
Hand-drawn ink outlines, soft watercolour shading, light from the upper left, natural slightly muted colours, for children aged 12 and up.
No animals unless listed, no people, no text, no numbers, no labels, no frames, no logo.
```

## Bogen S7: Bagger am Fluss (in Teilen, damit sich Arm und Schaufel bewegen)
Vorlage zum Hochladen: `assets/verkehr/laster_pritsche_v.png`, speichern als `assets/bogen_roh/bogen_S7.png`. Seit 27.12.2026 im Spiel (`python tools/bagger_teile.py`, scripts/FlussBau.gd).

```
Nine separate game objects in a grid of 3 columns and 3 rows. Use the uploaded truck only as a reference for camera angle, drawing style and line width. Do not draw the truck.
The first six objects are the separate parts of ONE yellow crawler excavator from the 1980s, like a construction kit for an animation. All parts have the same yellow paint, the same scale and the same light. The parts are NOT assembled.
Row 1, three-quarter view from above (isometric 2:1): (1) only the lower part of the excavator: two dark steel crawler tracks and the round turntable between them, the tracks run from the lower left to the upper right, nothing on top; (2) only the upper body, without tracks and without any arm: yellow engine housing, dark counterweight, driver's cab with windows and a driver with a white helmet, turned so that its front points to the upper left and we see its back and right side; (3) exactly the same upper body, without tracks and without any arm, turned so that its front points to the lower left and we see its front and its left side.
Row 2, exact flat side view, no perspective: (4) only the main boom, a long yellow slightly bent steel arm lying horizontally, a round joint at each end, one hydraulic cylinder along it; (5) only the dipper stick, a shorter straight yellow steel arm lying horizontally, a round joint at each end; (6) only the empty digging bucket, dark steel with teeth, opening to the left, joint at the top.
Row 3, three-quarter view from above (isometric 2:1): (7) a heap of river scrap: old car tyres, rusty barrels, a bent bicycle, wet and muddy; (8) a heap of broken grey concrete slabs with bent steel bars; (9) a diver in a black wetsuit with yellow mask and air tank, visible only from the chest upwards, waving, no water.
Every object isolated, centred in its own cell, nothing touches or crosses a cell, wide empty space between them.
Flat pure magenta (#FF00FF) background everywhere. No ground, no water, no base plate, no shadow on the background. No bright magenta inside the objects.
Hand-drawn ink outlines, soft watercolour shading, light from the upper left, natural slightly muted colours, for children aged 12 and up.
No text, no numbers, no labels, no frames, no logo, no brand name on the excavator.
```
