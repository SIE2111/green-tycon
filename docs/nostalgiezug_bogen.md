# Nostalgiezug: Dampflok und alte Personenwagen (Bogen V21)

Für Max' eigenes Gleis: Beim Aufstellen wählt man den Zug, dazu kommt der Nostalgiezug mit Dampflok.

- Bild zum Hochladen dazu: `assets/verkehr/zug_diesellok_v.png` (Größe, Blickwinkel, Stil)
- Ein Bild im Querformat 16:9, oben von vorne, unten von hinten
- Fertiges Bild einfach hier schicken, geschnitten wird es als `zug_dampflok`, `zug_nostalgie_gruen` und `zug_nostalgie_rot`

## Prompt zum Kopieren

```
One wide image, 16:9 landscape, with exactly SIX separate drawings arranged in a grid of 3 columns and 2 rows: three different railway vehicles, each one shown twice.
Use the uploaded picture as the reference for the camera angle, size, length, drawing style and line thickness. Do not draw the diesel locomotive itself.
Style: hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, warm natural colours, friendly, for children aged 12 and up. Light from the upper left.
Camera: isometric view from above at about 30 degrees.
Top row: the vehicle drives towards the lower right corner of the picture: you see its front and one long side, and the roof from above.
Bottom row: the same vehicle drives towards the upper right corner of the picture: you see its back and one long side, and the roof from above. Same design, same colours and same size as the drawing above it.
Column 1: old European tank steam locomotive from about 1900, without a separate tender: black round boiler, short chimney, brass dome, dark green driver's cab with a slightly rounded roof and small windows at the back, coal bunker behind the cab, red wheels with connecting rods, red buffer beam, two round lamps.
Column 2: old wooden passenger coach from about 1900, dark green, open entrance platforms with iron railings at both ends, a row of tall windows with cream frames, slightly rounded dark grey roof.
Column 3: the same kind of old passenger coach, but dark wine red with cream window frames.
All wheels stand on the ground. No driver and no passengers. No smoke and no steam. All three vehicles are drawn equally long.
Very important: wide empty pure white space between all six drawings and around them. Nothing touches or overlaps a neighbour.
Plain pure white background, no rails, no ground, no shadow on the ground, no grid lines, no frames, no text, no letters, no numbers, no labels, no logo.
```

## Bogen V22: Dampflok genau von vorne und von hinten

Das schräge Bild der Lok (V21) mit anhängen, dann diesen Text an Gemini:

```
Zeichne genau die Dampflok aus dem angehängten Bild noch einmal, in zwei Ansichten nebeneinander (2 x 1, beide gleich groß,
mit breitem Abstand):
1. links: genau von VORNE, sie fährt auf den Betrachter zu (Rauchkammertür rund in der Mitte, Schlot oben, zwei Puffer,
   rote Pufferbohle, Laternen).
2. rechts: genau von HINTEN (Rückwand des Führerhauses mit zwei runden Fenstern, Kohlenkasten, zwei Puffer, Schlussleuchten).
Blick leicht von oben (etwa 30 Grad), genau in der Mitte der Lok, keine Seitenwand sichtbar, senkrecht stehend.
Gleicher Zeichenstil, gleiche Farben, schwarze Umrisslinien. Hintergrund einfarbig reines Magenta (#FF00FF).
Kein Gleis, kein Boden, kein Schatten, kein Dampf, keine Schrift.
```

Ablegen als `assets/bogen_roh/bogen_V22.png`, dann `python tools/nostalgie_schneiden.py` und das Projekt einmal importieren.
