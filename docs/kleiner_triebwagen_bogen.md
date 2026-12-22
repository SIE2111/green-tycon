# Bogen V10: Kleiner Triebwagen in sechs Ansichten (Wunsch des Nutzers 22.12.2026)

Der kleine Triebwagen fährt allein auf dem Schienenkreis und auf selbst gemalten Gleisen. Er soll genau so aussehen wie die große Garnitur (Bogen V9: weiß, blattgrüner Streifen, helle Fenster, Stromabnehmer), nur als einzelner kurzer Wagen mit Führerstand an beiden Enden.

Auf dem Kreis fährt er in jede Richtung, darum braucht er mehr Ansichten als der große Zug: schräg nach rechts unten, schräg nach rechts oben, genau nach rechts, genau nach links, auf uns zu und von uns weg. Die anderen Richtungen entstehen im Spiel durch Spiegeln.

| Spalte | Obere Reihe | Untere Reihe | Dateien im Spiel |
|---|---|---|---|
| 1 | schräg nach rechts unten | schräg nach rechts oben | `tw_klein_v.png`, `tw_klein_h.png` |
| 2 | genau nach rechts | genau nach links | `tw_klein_o_v.png`, `tw_klein_o_h.png` |
| 3 | genau auf uns zu (nach unten) | genau von uns weg (nach oben) | `tw_klein_s_v.png`, `tw_klein_s_h.png` |

Jahr: 2000 bis 2040. Bild nach `assets/bogen_roh/bogen_V10.*`, dann `python tools/verkehr_schneiden.py V10`. Mipmaps beim Import anschalten (`mipmaps/generate=true`).

Umwelt-Bezug für den Spieltext: Ein kleiner Elektro-Triebwagen fährt auf Nebenstrecken mit Strom statt Diesel, ohne Abgas am Bahnsteig, und mit sauberem Strom ohne CO2.

## Prompt

```
One wide image, 16:9 landscape, with exactly SIX separate drawings arranged in a grid of 3 columns and 2 rows: ONE small electric railcar (a single short car, about half as long as a normal train car), shown from six different directions.
Use the uploaded picture (the finished multiple-unit train) only as a reference for the drawing style, the colours and the design. The small railcar must look exactly like that train: white body with a leaf green stripe and a thin dark grey skirt, big light blue windows, flat modern roof with air-conditioning boxes, one grey pantograph on the roof, small bicycle symbol on the side. Same rounded driver cabin shape, same headlights.
Style: hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, warm natural colours, friendly, for children aged 12 and up. Light from the upper left.
Camera: isometric view from above at about 30 degrees, like in the uploaded picture.
The railcar has a driver cabin at BOTH ends, so front and back look the same. All six drawings show the same car with the same size.
Top row, from left to right:
1. the car drives diagonally towards the lower right corner of the picture (we see the front end and one long side and the roof)
2. the car drives exactly to the right side of the picture, straight sideways (we see one long side and the roof, the front end points to the right)
3. the car drives straight towards us, down the picture (we see the front end, a little of the roof and a little of one side)
Bottom row, from left to right:
4. the car drives diagonally towards the upper right corner of the picture (we see the back end and one long side and the roof)
5. the car drives exactly to the left side of the picture, straight sideways (we see the other long side and the roof, the front end points to the left)
6. the car drives straight away from us, up the picture (we see the rear end, a little of the roof and a little of one side)
All wheels (railway bogies) stand on the ground. No driver visible. No text, no letters, no numbers, no logo, no smoke.
Very important: wide empty pure white space between all six drawings and around them. Nothing touches or overlaps a neighbour.
Plain pure white background, no shadow on the ground, no track, no grid lines, no frames, no labels.
```

## Einbau im Spiel

Sobald die Bilder da sind, zeichnet der Kreiszug (`RingZug._zeichne_bild`) den kleinen Triebwagen mit dem passenden Bild je Fahrtrichtung (acht Richtungen, die gespiegelten aus dem Spiegelbild).
