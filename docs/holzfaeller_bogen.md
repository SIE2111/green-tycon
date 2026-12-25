# Holzfäller am Sägewerk

Bisher zeichnet das Spiel die zwei Holzfäller aus einfachen Formen. Mit diesem einen Bild werden sie richtige Zeichnungen.

- **Vorlage zum Hochladen:** `assets/gebaeude/wuerstelbude_1.png` (Blickwinkel und Stil)
- **Bild ablegen als:** `assets/bogen_roh/bogen_H1.png` (oder .jpg)
- **Danach:** `python tools/holzfaeller_schneiden.py`, das macht `assets/verkehr/holz_<pose>.png`. Der zweite Holzfäller bekommt von selbst ein blaues Hemd, die Gegenrichtung spiegelt das Spiel.

## Metadaten

| Feld | Zeile, Spalte | id | im Spiel |
|---|---|---|---|
| 1 | oben 1 | `geh1_v` | geht mit der Axt, linker Fuß vorn |
| 2 | oben 2 | `geh2_v` | geht mit der Axt, rechter Fuß vorn |
| 3 | oben 3 | `trag1_v` | trägt den Stamm, linker Fuß vorn |
| 4 | oben 4 | `trag2_v` | trägt den Stamm, rechter Fuß vorn |
| 5 | unten 1 | `geh_h` | geht mit der Axt, von hinten |
| 6 | unten 2 | `trag_h` | trägt den Stamm, von hinten |
| 7 | unten 3 | `axt1` | holt mit der Axt aus |
| 8 | unten 4 | `axt2` | schlägt zu |

## Bogen H1: Holzfäller

```
One wide image, 16:9 landscape, with exactly EIGHT separate drawings arranged in a grid of 4 columns and 2 rows: the SAME lumberjack in eight different poses.
Use the uploaded picture only as a reference for the camera angle, the drawing style and the colours. Do not draw the building.
Style: hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, warm natural colours, friendly, for children aged 12 and up. Light from the upper left.
Camera: isometric view from above at about 30 degrees, exactly like in the uploaded picture. The paths in the game run diagonally.
The man: friendly strong lumberjack with a short brown beard, bright yellow safety helmet, strong pure red checked flannel shirt, dark blue work trousers with braces, brown leather boots, brown work gloves. Nothing else in the picture is red. Slightly big head and simple strong colours, so that the figure stays readable at only 40 pixels height. Exactly the same person, clothes and body size in all eight drawings, always the full body from helmet to boots.
Top row, all four walk towards the lower right corner of the picture, you see the face and the front:
Column 1: walking, left foot in front, a long axe with a wooden handle resting on his shoulder.
Column 2: the same, right foot in front.
Column 3: walking, left foot in front, he carries a short brown tree trunk with light sawn ends on his shoulder and holds it with both hands, no axe. The trunk is about as long as the man is tall.
Column 4: the same with the trunk, right foot in front.
Bottom row:
Column 1: walking towards the upper right corner of the picture, seen from behind, axe on his shoulder.
Column 2: walking towards the upper right corner of the picture, seen from behind, carrying the same tree trunk on his shoulder, no axe.
Column 3: standing with legs apart, facing right, swinging the axe back high over his shoulder with both hands. No tree.
Column 4: standing in the same place, facing right, the axe has just struck at hip height to the right, body bent forward, three small wood chips close to the axe blade. No tree.
Very important: wide empty pure white space between all eight drawings and around them. Nothing touches or overlaps a neighbour, also not the axe or the trunk.
Plain pure white background, no shadow on the ground, no grass, no tree, no grid lines, no frames, no text, no letters, no numbers, no labels, no logo.
```
