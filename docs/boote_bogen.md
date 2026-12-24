# Boote und Anlegestelle: Bild-Prompts und Metadaten

## So geht es
1. Bei Gemini die Vorlage hochladen (steht bei jedem Bogen) und den Prompt ganz kopieren.
2. Prüfen: richtige Reihenfolge, viel weißer Abstand, kein Wasser gemalt, keine Schrift.
3. Bild an Claude schicken oder speichern: `assets/bogen_roh/bogen_26.png`, `bogen_V12.png`, `bogen_V13.png` (auch jpg oder webp).

Zerschneiden macht Claude (`python tools/verkehr_schneiden.py` und `python tools/bogen_schneiden.py`). Ohne Bild zeichnet das Spiel einfache Boote.

## Metadaten: Gebäude
Preise mit Aufschlag der 1990er, so wie auf der Baukarte.

| id | Name | ab | Größe | Preis | Bauzeit | Einnahmen je Monat | Arbeitsplätze | Wirkung | Was man lernt |
|---|---|---|---|---|---|---|---|---|---|
| anlegestelle | Anlegestelle | 1990 | 2x2, nur am Flussufer | 27.000 € | 90 Tage | etwa 300 € | 4 | Freizeit 4 Punkte; Schiff mit Diesel: 4 t CO2 im Jahr | Ein Diesel-Schiff rußt und macht CO2. Mit Strom von der Sonne geht es ohne. |

**Umrüsten:** ab 2000 fährt das Ausflugsschiff auf Wunsch mit Solar, einmalig 8.000 €. Danach macht es kein CO2 mehr (4 t weniger im Jahr).

## Metadaten: Boote
Alle fahren von selbst. Kohlekahn, Ruderboot, Tretboot und Kanu sind nur Schmuck.

| id | Name | im Spiel | Bogen | Wann es fährt |
|---|---|---|---|---|
| boot_kohle | Kohlekahn (Brachvogel) | 1980 bis 2020 | V12, Spalte 1 | solange das Kohlekraftwerk Kohle braucht |
| boot_ruder | Ruderboot | ab 1980 | V12, Spalte 2 | immer |
| boot_ausflug | Ausflugsschiff mit Diesel | ab 1990 | V12, Spalte 3 | sobald die Anlegestelle fertig ist |
| boot_kanu | Kanu | ab 1990 | V12, Spalte 4 | erst bei mindestens 50 % sauberem Wasser |
| boot_solar | Solar-Ausflugsschiff | ab 2000 | V13, Spalte 1 | nach dem Umrüsten |
| boot_tret | Tretboot | ab 2000 | V13, Spalte 2 | mit Anlegestelle |
| boot_faehre | Elektro-Fähre | ab 2015 | V13, Spalte 3 | mit Anlegestelle |
| boot_muell | Müllsammel-Boot | ab 2020 | V13, Spalte 4 | mit Anlegestelle |
| boot_fracht | Elektro-Frachtschiff | ab 2021 | V14 | wenn der Kohlekahn nicht mehr fährt; nur Schmuck |

## Bogen 26: Anlegestelle (ein einzelnes Bild)
Vorlage zum Hochladen: `assets/gebaeude_roh/biomasse_1.webp`

```
One single isometric game building, centered, 1:1 square image.
Use the uploaded picture only as a reference for drawing style, camera angle and plot shape.
Style: hand-drawn ink outlines with soft watercolor and gouache shading, detailed but readable, classic city building game.
True isometric 2:1 view from the south, 30 degrees from above, light from the upper left.
A river landing stage for excursion boats, standing in the water on thick wooden posts. The whole plot is one flat wooden deck, shown as a diamond. The lower right edge is the river bank, with a short ramp and a small gate. The upper left edge is the side where the boats dock: no railing there, only four mooring posts with ropes and two old car tyres as fenders.
On the deck: a small wooden ticket hut with a green roof near the right corner, two benches, a lifebuoy on a post, a lantern, two flower tubs, a bicycle rack.
Do not draw any boat. Do not draw water, below the deck there are only the posts.
Plain pure white background, wide white space around, no grid lines, no text, no numbers, no labels, no logo, no people.
```

## Bogen V12: Boote ab 1980 und 1990
Vorlage zum Hochladen: `assets/gebaeude/wuerstelbude_1.png`

Reihenfolge: Kohlekahn (Brachvogel), Ruderboot, Ausflugsschiff mit Diesel, Kanu

```
One wide image, 16:9 landscape, with exactly EIGHT separate drawings arranged in a grid of 4 columns and 2 rows: four different river boats, each one shown twice.
Use the uploaded picture only as a reference for the camera angle, the drawing style and the colours. Do not draw the building.
Style: hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, warm natural colours, friendly, for children aged 12 and up. Light from the upper left.
Camera: isometric view from above at about 30 degrees, exactly like in the uploaded picture. The streets in the game run diagonally.
Top row: the boat sails towards the lower right corner of the picture: you see its bow and one long side, and the deck from above.
Bottom row: the same boat sails towards the upper right corner of the picture: you see its stern and one long side, and the deck from above. Same design, same colours and same size as the drawing above it.
Draw only the boats, no water, no waves, no reflection: each hull ends in a clean straight waterline at the bottom. No name on the hull, no flag, no brand logo, no smoke. All four boats are drawn equally long, no matter how big they are in reality.
Column 1: long flat old river barge, rusty dark red and black hull, open hold full of black coal, small wheelhouse and a short black chimney at the back
Column 2: small brown wooden rowing boat, a man and a child inside, two oars in the water
Column 3: small 1990s river excursion ship, white hull with a dark blue stripe, long passenger cabin with big windows, open deck with benches at the back, short exhaust chimney
Column 4: slim leaf green canoe with two paddling people in orange life jackets
Very important: wide empty pure white space between all eight drawings and around them. Nothing touches or overlaps a neighbour.
Plain pure white background, no shadow on the ground, no street, no grid lines, no frames, no text, no letters, no numbers, no labels, no logo.
```

## Bogen V13: Saubere Boote ab 2000
Vorlage zum Hochladen: `assets/gebaeude/wuerstelbude_1.png`

Reihenfolge: Solar-Ausflugsschiff, Tretboot, Elektro-Fähre, Müllsammel-Boot

```
One wide image, 16:9 landscape, with exactly EIGHT separate drawings arranged in a grid of 4 columns and 2 rows: four different river boats, each one shown twice.
Use the uploaded picture only as a reference for the camera angle, the drawing style and the colours. Do not draw the building.
Style: hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, warm natural colours, friendly, for children aged 12 and up. Light from the upper left.
Camera: isometric view from above at about 30 degrees, exactly like in the uploaded picture. The streets in the game run diagonally.
Top row: the boat sails towards the lower right corner of the picture: you see its bow and one long side, and the deck from above.
Bottom row: the same boat sails towards the upper right corner of the picture: you see its stern and one long side, and the deck from above. Same design, same colours and same size as the drawing above it.
Draw only the boats, no water, no waves, no reflection: each hull ends in a clean straight waterline at the bottom. No name on the hull, no flag, no brand logo, no smoke. All four boats are drawn equally long, no matter how big they are in reality.
Column 1: modern river excursion ship, white hull with a leaf green stripe, big glass passenger cabin, the whole slightly curved roof covered with dark blue solar cells, no chimney
Column 2: small yellow pedal boat with two seats, two children pedalling, small sun roof
Column 3: small modern electric passenger ferry, flat white and turquoise hull with a railing, two bicycles on the open deck, small glass wheelhouse, no chimney
Column 4: small solar powered river cleaning boat with two hulls, a conveyor belt at the front lifting plastic bottles out of the water into an open container, solar panels on the roof, green and white
Very important: wide empty pure white space between all eight drawings and around them. Nothing touches or overlaps a neighbour.
Plain pure white background, no shadow on the ground, no street, no grid lines, no frames, no text, no letters, no numbers, no labels, no logo.
```

## Bogen V14: Elektro-Frachtschiff (ein Schiff, zwei Ansichten)
Vorlage zum Hochladen: `assets/verkehr/boot_kohle_v.png`, speichern als `assets/bogen_roh/bogen_V14.png`. Bis dahin zeichnet das Spiel das Schiff selbst.

```
One square image, 1:1, with exactly TWO separate drawings, one above the other, of the same object: long flat modern electric cargo river barge, dark green hull with a white stripe, row of colourful shipping containers on the open deck, the two containers closest to the back are bright green battery containers with a big yellow lightning bolt, modern white wheelhouse with big windows at the back, no chimney.
Use the uploaded picture only as a reference for the camera angle, the drawing style and the colours. Do not copy the old coal barge.
Style: hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, warm natural colours, friendly, for children aged 12 and up. Light from the upper left.
Camera: isometric view from above at about 30 degrees, exactly like in the uploaded picture. The streets in the game run diagonally.
Top drawing: the boat sails towards the lower right corner of the picture: you see its bow and one long side, and the deck from above.
Bottom drawing: the same boat sails towards the upper right corner of the picture: you see its stern and one long side, and the deck from above. Same design, same colours and same size as the drawing above it.
Draw only the boats, no water, no waves, no reflection: each hull ends in a clean straight waterline at the bottom. No name on the hull, no flag, no brand logo, no smoke.
Very important: wide empty pure white space between the two drawings and around them. They do not touch or overlap.
Plain pure white background, no shadow on the ground, no street, no grid lines, no frames, no text, no letters, no numbers, no labels, no logo.
```
