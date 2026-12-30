# Bilder für die Stadt-Projekte (alle 5 Jahre)

Zwei Bilder mit Gemini. Vorlage zum Hochladen: `assets/gebaeude/wuerstelbude_1.png` (Blickwinkel und Stil).
Die Schienen der Straßenbahn zeichnet der Code, dafür braucht es kein Bild.

## Bogen P1: Straßenbahn
Bild nach `assets/bogen_roh/bogen_P1.png`. Ziel: `assets/verkehr/strassenbahn_v.png` (vorn) und `strassenbahn_h.png` (hinten).

```
One wide image, 16:9 landscape, with exactly TWO separate drawings side by side: the same tram, shown twice.
Use the uploaded picture only as a reference for the camera angle, the drawing style and the colours. Do not draw the building.
Style: hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, warm natural colours, friendly, for children aged 12 and up. Light from the upper left.
Camera: isometric view from above at about 30 degrees, exactly like in the uploaded picture. The streets in the game run diagonally.
The tram: a 1980s German city tram with two short joined cars, cream and green paint, large light blue windows, a pantograph on the roof. No driver visible, no line number, no text.
Left drawing: the tram drives towards the lower right corner of the picture: you see its front and one long side, and the roof from above.
Right drawing: the same tram drives towards the upper right corner of the picture: you see its back and one long side, and the roof from above. Same design and same size.
Very important: wide empty pure white space between the two drawings and around them.
Plain pure white background, no rails, no street, no overhead wire, no shadow on the ground, no frames, no letters, no logo.
```

## Bogen P2: Dinge für die anderen Projekte
Bild nach `assets/bogen_roh/bogen_P2.png`. Reihenfolge: 4 Spalten, 2 Reihen. Ziel: `assets/landschaft/<id>.png`.

| Nr | id | Projekt |
|---|---|---|
| 1 | natriumlampe | 1981 Neue Straßenlampen |
| 2 | led_lampe | 2006 LED-Straßenlampen |
| 3 | ladestation | 2011 Ladestationen |
| 4 | biotonne | 2001 Biotonne und Biogas |
| 5 | heizzentrale | 1996 Fernwärme |
| 6 | moor | 2021 Moor wieder nass |
| 7 | regenbeet | 2026 Schwammstadt |
| 8 | elektrolyseur | 2031 Grüner Wasserstoff |

```
One wide image, 16:9 landscape, with exactly EIGHT separate small objects arranged in a grid of 4 columns and 2 rows.
Use the uploaded picture only as a reference for the camera angle, the drawing style and the colours. Do not draw the building.
Style: hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, warm natural colours, friendly, for children aged 12 and up. Light from the upper left. Isometric view from above at about 30 degrees.
Top row, from left to right:
1: tall 1980s street lamp with a grey metal pole and a warm orange-yellow glowing sodium lamp head
2: slim modern street lamp with a flat LED head giving white light
3: modern electric car charging station, a white and green column with a cable
4: brown organic waste wheelie bin, lid open, with vegetable scraps
Bottom row, from left to right:
5: small district heating plant house with thick insulated pipes coming out of the ground
6: patch of wet bog with dark water, reeds, peat moss and a frog
7: rain garden: a shallow planted hollow with grasses and flowers, collecting rain water next to a kerb
8: hydrogen electrolyser: a white container unit with two round storage tanks and pipes
Very important: wide empty pure white space between all eight objects and around them. Nothing touches or overlaps a neighbour.
Plain pure white background, no shadow on the ground, no street, no grid lines, no frames, no text, no letters, no numbers, no labels, no logo.
```

Solardächer (1991): Module kommen aus `python tools/solardach.py`, der Stromspeicher (2016) nimmt das vorhandene Bild.
